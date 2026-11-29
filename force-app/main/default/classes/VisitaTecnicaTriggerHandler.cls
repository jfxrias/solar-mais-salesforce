public with sharing class VisitaTecnicaTriggerHandler {
    private static final String STATUS_AGENDADA = 'Agendada';
    @TestVisible
    private static final String MSG_DUPLICIDADE = 'Já existe uma Visita Técnica agendada para esta Conta nesta mesma data.';

    public static void validarAgendamentoDuplicado(List<Visita_T_cnica__c> novasVisitas) {
        Set<Id> contaIds = new Set<Id>();
        Set<Date> datasVisita = new Set<Date>();
        Set<Id> visitasNoLoteIds = new Set<Id>();
        List<Visita_T_cnica__c> visitasAgendadas = new List<Visita_T_cnica__c>();

        for (Visita_T_cnica__c visita : novasVisitas) {
            if (visita.Id != null) {
                visitasNoLoteIds.add(visita.Id);
            }
            if (visita.Status__c == STATUS_AGENDADA && visita.Conta__c != null && visita.Data_da_visita__c != null) {
                contaIds.add(visita.Conta__c);
                datasVisita.add(visita.Data_da_visita__c);
                visitasAgendadas.add(visita);
            }
        }

        if (visitasAgendadas.isEmpty()) {
            return;
        }

        Set<String> chavesExistentes = new Set<String>();
        for (Visita_T_cnica__c existente : [
            SELECT Id, Conta__c, Data_da_visita__c
            FROM Visita_T_cnica__c
            WHERE Status__c = :STATUS_AGENDADA
              AND Conta__c IN :contaIds
              AND Data_da_visita__c IN :datasVisita
              AND Id NOT IN :visitasNoLoteIds
        ]) {
            chavesExistentes.add(gerarChave(existente.Conta__c, existente.Data_da_visita__c));
        }

        Set<String> chavesNoLote = new Set<String>();
        for (Visita_T_cnica__c visita : visitasAgendadas) {
            String chave = gerarChave(visita.Conta__c, visita.Data_da_visita__c);

            if (chavesExistentes.contains(chave) || chavesNoLote.contains(chave)) {
                visita.addError(MSG_DUPLICIDADE);
            } else {
                chavesNoLote.add(chave);
            }
        }
    }

    private static String gerarChave(Id contaId, Date dataVisita) {
        return String.valueOf(contaId) + '_' + String.valueOf(dataVisita);
    }
}