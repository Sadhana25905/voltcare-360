trigger ServiceVisitTrigger on Service_Visit__c (before insert) {
    TechnicianAssigner.assign(Trigger.new);
}
