@IsTest
private class VisitasContaControllerTest {

    @IsTest
    static void deveRetornarVisitasDaConta() {
        Account conta = new Account(Name = 'Solar Teste LWC');
        insert conta;

        List<Visita_T_cnica__c> visitas = new List<Visita_T_cnica__c>{
            new Visita_T_cnica__c(
                Conta__c = conta.Id,
                Data_da_visita__c = Date.today().addDays(2),
                Consumo_mensal_kWh__c = 400,
                Tipo_de_Im_vel__c = 'Residencial',
                Status__c = 'Agendada'
            ),
            new Visita_T_cnica__c(
                Conta__c = conta.Id,
                Data_da_visita__c = Date.today().addDays(5),
                Consumo_mensal_kWh__c = 800,
                Tipo_de_Im_vel__c = 'Comercial',
                Status__c = 'Solicitada'
            )
        };
        insert visitas;

        Test.startTest();
        List<Visita_T_cnica__c> resultado = VisitasContaController.getVisitasPorConta(conta.Id);
        List<Visita_T_cnica__c> vazio = VisitasContaController.getVisitasPorConta(null);
        Test.stopTest();

        Assert.areEqual(2, resultado.size(), 'Deveria retornar as 2 visitas da conta.');
        Assert.areEqual(Date.today().addDays(5), resultado[0].Data_da_visita__c, 'Deve ordenar da data mais recente para a mais antiga.');
        Assert.areEqual(0, vazio.size(), 'Conta nula deve retornar lista vazia.');
    }
}