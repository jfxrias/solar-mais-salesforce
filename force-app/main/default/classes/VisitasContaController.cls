public with sharing class VisitasContaController {
    @AuraEnabled(cacheable=true)
    public static List<Visita_T_cnica__c> getVisitasPorConta(Id contaId) {
        if (contaId == null) {
            return new List<Visita_T_cnica__c>();
        }

        return [
            SELECT Id, Name, Data_da_visita__c, Tipo_de_Im_vel__c,
                   Consumo_mensal_kWh__c, Status__c, Valor_estimado_R__c
            FROM Visita_T_cnica__c
            WHERE Conta__c = :contaId
            WITH USER_MODE
            ORDER BY Data_da_visita__c DESC
        ];
    }
}