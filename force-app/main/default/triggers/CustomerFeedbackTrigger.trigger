trigger CustomerFeedbackTrigger on Customer_Feedback__c (after insert, after update) {
    FeedbackAlerts.check(Trigger.new, Trigger.oldMap);
}
