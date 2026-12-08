/**
 * Creates a high-priority Task for the Inventory Clerk when a Spare Part
 * drops to its reorder level after parts are used.
 */
public without sharing class LowStockAlerts {
    public static void check(List<Part_Usage__c> newRows, Map<Id, Part_Usage__c> oldMap) {
        Map<Id, Decimal> used = new Map<Id, Decimal>();
        for (Part_Usage__c p : newRows) {
            if (p.Spare_Part__c == null || p.Quantity__c == null) {
                continue;
            }
            Decimal delta = p.Quantity__c;
            if (oldMap != null && oldMap.containsKey(p.Id) && oldMap.get(p.Id).Quantity__c != null) {
                delta -= oldMap.get(p.Id).Quantity__c;
            }
            Decimal current = used.containsKey(p.Spare_Part__c) ? used.get(p.Spare_Part__c) : 0;
            used.put(p.Spare_Part__c, current + delta);
        }
        if (used.isEmpty()) {
            return;
        }

        List<Spare_Part__c> lowParts = new List<Spare_Part__c>();
        for (Spare_Part__c sp : [
            SELECT Id, Name, Available_Stock__c, Reorder_Level__c
            FROM Spare_Part__c
            WHERE Id IN :used.keySet()
        ]) {
            Decimal available = sp.Available_Stock__c == null ? 0 : sp.Available_Stock__c;
            Decimal level = sp.Reorder_Level__c == null ? 0 : sp.Reorder_Level__c;
            if (used.get(sp.Id) > 0 && (available - used.get(sp.Id)) <= level) {
                lowParts.add(sp);
            }
        }
        if (lowParts.isEmpty()) {
            return;
        }

        Set<Id> alreadyAlerted = new Set<Id>();
        for (Task t : [
            SELECT WhatId FROM Task
            WHERE WhatId IN :new Map<Id, Spare_Part__c>(lowParts).keySet()
            AND IsClosed = false AND Subject LIKE 'Low stock:%'
        ]) {
            alreadyAlerted.add(t.WhatId);
        }

        Id ownerId = findOwner();
        List<Task> tasks = new List<Task>();
        for (Spare_Part__c sp : lowParts) {
            if (alreadyAlerted.contains(sp.Id)) {
                continue;
            }
            tasks.add(new Task(
                WhatId = sp.Id,
                OwnerId = ownerId,
                Subject = 'Low stock: ' + sp.Name,
                Priority = 'High',
                Status = 'Not Started',
                Description = 'Spare part ' + sp.Name + ' has reached its reorder level (' + sp.Reorder_Level__c + '). Please reorder.'
            ));
        }
        if (!tasks.isEmpty()) {
            Database.insert(tasks, false);
        }
    }

    private static Id findOwner() {
        List<PermissionSetAssignment> assignments = [
            SELECT AssigneeId FROM PermissionSetAssignment
            WHERE PermissionSet.Name = 'Inventory_Clerk' AND Assignee.IsActive = true
            LIMIT 1
        ];
        return assignments.isEmpty() ? UserInfo.getUserId() : assignments[0].AssigneeId;
    }
}
