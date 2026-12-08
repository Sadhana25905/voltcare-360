/**
 * Blocks a Part Usage that needs more parts than the Spare Part has in stock.
 */
public without sharing class StockGuard {
    public static void check(List<Part_Usage__c> newRows, Map<Id, Part_Usage__c> oldMap) {
        Set<Id> partIds = new Set<Id>();
        for (Part_Usage__c p : newRows) {
            if (p.Spare_Part__c != null) {
                partIds.add(p.Spare_Part__c);
            }
        }
        if (partIds.isEmpty()) {
            return;
        }

        Map<Id, Spare_Part__c> parts = new Map<Id, Spare_Part__c>(
            [SELECT Id, Name, Available_Stock__c FROM Spare_Part__c WHERE Id IN :partIds]
        );
        Map<Id, Decimal> remaining = new Map<Id, Decimal>();
        for (Spare_Part__c sp : parts.values()) {
            remaining.put(sp.Id, sp.Available_Stock__c == null ? 0 : sp.Available_Stock__c);
        }

        for (Part_Usage__c p : newRows) {
            if (p.Spare_Part__c == null || p.Quantity__c == null) {
                continue;
            }
            Decimal need = p.Quantity__c;
            if (oldMap != null && oldMap.containsKey(p.Id)) {
                Part_Usage__c o = oldMap.get(p.Id);
                if (o.Spare_Part__c == p.Spare_Part__c && o.Quantity__c != null) {
                    need -= o.Quantity__c;
                }
            }
            Decimal left = remaining.get(p.Spare_Part__c);
            if (need > left) {
                p.addError('Not enough stock for ' + parts.get(p.Spare_Part__c).Name + '. Available: ' + left);
            } else {
                remaining.put(p.Spare_Part__c, left - need);
            }
        }
    }
}
