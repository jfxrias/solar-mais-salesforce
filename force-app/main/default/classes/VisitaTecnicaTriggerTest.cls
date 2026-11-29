@IsTest
private class VisitaTecnicaTriggerTest {

    @TestSetup
    static void setupData() {
        Account contaAlpha = new Account(Name = 'Energia Alpha Ltda');
        Account contaBeta = new Account(Name = 'Condominio Beta');
        insert new List<Account>{ contaAlpha, contaBeta };

        Contact contato = new Contact(
            FirstName = 'Carlos',
            LastName = 'Silva',
            Email = 'carlos.silva@solarmais.test',
            AccountId = contaAlpha.Id
        );
        insert contato;
    }

    private static Visita_T_cnica__c criarVisita(Id contaId, Id contatoId, Date dataVisita, String status) {
        return new Visita_T_cnica__c(
            Conta__c = contaId,
            Contato__c = contatoId,
            Data_da_visita__c = dataVisita,
            Consumo_mensal_kWh__c = 450,
            Tipo_de_Im_vel__c = 'Residencial',
            Status__c = status
        );
    }

    @IsTest
    static void devePermitirAgendamentosSemConflito() {
        List<Account> contas = [SELECT Id FROM Account ORDER BY Name ASC];
        Contact contato = [SELECT Id FROM Contact LIMIT 1];
        Date dataBase = Date.today().addDays(5);

        List<Visita_T_cnica__c> visitas = new List<Visita_T_cnica__c>{
            criarVisita(contas[0].Id, contato.Id, dataBase, 'Agendada'),
            criarVisita(contas[0].Id, contato.Id, dataBase.addDays(1), 'Agendada'),
            criarVisita(contas[1].Id, null, dataBase, 'Agendada')
        };

        Test.startTest();
        insert visitas;
        Test.stopTest();

        Integer totalInserido = [SELECT COUNT() FROM Visita_T_cnica__c];
        Assert.areEqual(3, totalInserido, 'As tres visitas sem conflito deveriam ter sido inseridas.');
    }

    @IsTest
    static void deveBloquearDuplicidadeContraBanco() {
        Account conta = [SELECT Id FROM Account WHERE Name = 'Energia Alpha Ltda' LIMIT 1];
        Contact contato = [SELECT Id FROM Contact LIMIT 1];
        Date dataVisita = Date.today().addDays(6);

        insert criarVisita(conta.Id, contato.Id, dataVisita, 'Agendada');

        Visita_T_cnica__c duplicada = criarVisita(conta.Id, contato.Id, dataVisita, 'Agendada');

        Test.startTest();
        try {
            insert duplicada;
            Assert.fail('Deveria ter bloqueado a segunda visita agendada na mesma conta e data.');
        } catch (DmlException e) {
            Assert.isTrue(
                e.getMessage().contains(VisitaTecnicaTriggerHandler.MSG_DUPLICIDADE),
                'Mensagem de erro inesperada: ' + e.getMessage()
            );
        }
        Test.stopTest();
    }

    @IsTest
    static void deveBloquearDuplicidadeNoMesmoLote() {
        Account conta = [SELECT Id FROM Account WHERE Name = 'Energia Alpha Ltda' LIMIT 1];
        Contact contato = [SELECT Id FROM Contact LIMIT 1];
        Date dataVisita = Date.today().addDays(7);

        List<Visita_T_cnica__c> lote = new List<Visita_T_cnica__c>{
            criarVisita(conta.Id, contato.Id, dataVisita, 'Agendada'),
            criarVisita(conta.Id, contato.Id, dataVisita, 'Agendada')
        };

        Test.startTest();
        List<Database.SaveResult> resultados = Database.insert(lote, false);
        Test.stopTest();

        Assert.isTrue(resultados[0].isSuccess(), 'A primeira visita do lote deveria passar.');
        Assert.isFalse(resultados[1].isSuccess(), 'A segunda visita duplicada no lote deveria falhar.');
        Assert.areEqual(
            VisitaTecnicaTriggerHandler.MSG_DUPLICIDADE,
            resultados[1].getErrors()[0].getMessage()
        );
    }

    @IsTest
    static void devePermitirAtualizarPropriaVisitaSemBloquear() {
        Account conta = [SELECT Id FROM Account WHERE Name = 'Energia Alpha Ltda' LIMIT 1];
        Contact contato = [SELECT Id FROM Contact LIMIT 1];
        Visita_T_cnica__c visita = criarVisita(conta.Id, contato.Id, Date.today().addDays(8), 'Agendada');
        insert visita;

        visita.Consumo_mensal_kWh__c = 600;

        Test.startTest();
        update visita;
        Test.stopTest();

        Visita_T_cnica__c atualizada = [SELECT Consumo_mensal_kWh__c FROM Visita_T_cnica__c WHERE Id = :visita.Id];
        Assert.areEqual(600, atualizada.Consumo_mensal_kWh__c);
    }

    @IsTest
    static void deveBloquearUpdateQueGereDuplicidade() {
        Account conta = [SELECT Id FROM Account WHERE Name = 'Energia Alpha Ltda' LIMIT 1];
        Contact contato = [SELECT Id FROM Contact LIMIT 1];
        Date dataVisita = Date.today().addDays(9);

        Visita_T_cnica__c agendada = criarVisita(conta.Id, contato.Id, dataVisita, 'Agendada');
        Visita_T_cnica__c solicitada = criarVisita(conta.Id, contato.Id, dataVisita, 'Solicitada');
        insert new List<Visita_T_cnica__c>{ agendada, solicitada };

        solicitada.Status__c = 'Agendada';

        Test.startTest();
        try {
            update solicitada;
            Assert.fail('Update que gera duplicidade de agendamento deveria falhar.');
        } catch (DmlException e) {
            Assert.isTrue(e.getMessage().contains(VisitaTecnicaTriggerHandler.MSG_DUPLICIDADE));
        }
        Test.stopTest();
    }

    @IsTest
    static void devePermitirMesmaDataQuandoStatusNaoForAgendada() {
        Account conta = [SELECT Id FROM Account WHERE Name = 'Energia Alpha Ltda' LIMIT 1];
        Contact contato = [SELECT Id FROM Contact LIMIT 1];
        Date dataVisita = Date.today().addDays(10);

        insert criarVisita(conta.Id, contato.Id, dataVisita, 'Agendada');

        Visita_T_cnica__c cancelada = criarVisita(conta.Id, contato.Id, dataVisita, 'Cancelada');

        Test.startTest();
        insert cancelada;
        Test.stopTest();

        Integer total = [SELECT COUNT() FROM Visita_T_cnica__c WHERE Conta__c = :conta.Id AND Data_da_visita__c = :dataVisita];
        Assert.areEqual(2, total, 'Deve permitir outra visita na mesma data se o status nao for Agendada.');
    }
}