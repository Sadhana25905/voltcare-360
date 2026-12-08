trigger PartUsageTrigger on Part_Usage__c (before insert, before update, after insert, after update) {
    if (Trigger.isBefore) {
        StockGuard.check(Trigger.new, Trigger.oldMap);
    } else {
        LowStockAlerts.check(Trigger.new, Trigger.oldMap);
    }
}
