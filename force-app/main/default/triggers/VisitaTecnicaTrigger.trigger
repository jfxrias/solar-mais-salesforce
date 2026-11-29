trigger VisitaTecnicaTrigger on Visita_T_cnica__c (before insert, before update) {
    if (Trigger.isBefore && (Trigger.isInsert || Trigger.isUpdate)) {
        VisitaTecnicaTriggerHandler.validarAgendamentoDuplicado(Trigger.new);
    }
}