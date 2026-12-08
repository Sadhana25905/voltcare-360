/**
 * Creates a high-priority Task for the Quality Lead when a customer
 * gives a low rating (2 or below).
 */
public without sharing class FeedbackAlerts {
    private static final Decimal LOW_RATING = 2;

    public static void check(List<Customer_Feedback__c> newRows, Map<Id, Customer_Feedback__c> oldMap) {
        List<Customer_Feedback__c> low = new List<Customer_Feedback__c>();
        for (Customer_Feedback__c f : newRows) {
            if (f.Rating__c == null || f.Rating__c > LOW_RATING) {
                continue;
            }
            Boolean ratingChanged = oldMap == null
                || !oldMap.containsKey(f.Id)
                || oldMap.get(f.Id).Rating__c != f.Rating__c;
            if (ratingChanged) {
                low.add(f);
            }
        }
        if (low.isEmpty()) {
            return;
        }

        Id ownerId = findOwner();
        List<Task> tasks = new List<Task>();
        for (Customer_Feedback__c f : low) {
            tasks.add(new Task(
                WhatId = f.Id,
                OwnerId = ownerId,
                Subject = 'Low rating: follow up with customer',
                Priority = 'High',
                Status = 'Not Started',
                ActivityDate = Date.today().addDays(2),
                Description = 'Customer gave a rating of ' + f.Rating__c + '. Please review the case and call the customer.'
            ));
        }
        Database.insert(tasks, false);
    }

    private static Id findOwner() {
        List<PermissionSetAssignment> assignments = [
            SELECT AssigneeId FROM PermissionSetAssignment
            WHERE PermissionSet.Name = 'Quality_Lead' AND Assignee.IsActive = true
            LIMIT 1
        ];
        return assignments.isEmpty() ? UserInfo.getUserId() : assignments[0].AssigneeId;
    }
}
