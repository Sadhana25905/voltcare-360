@IsTest
private class FeedbackAndWorkloadTests {
    private static Service_Center__c makeCenter() {
        Service_Center__c c = new Service_Center__c(Name = 'Hyderabad Test', State__c = 'Telangana', Country__c = 'India');
        insert c;
        return c;
    }

    private static Case makeCase(Id centerId) {
        Case c = new Case(
            Subject = 'Test case', Status = 'New', Origin = 'Phone',
            Service_Center__c = centerId, Product_Category__c = 'Air Conditioner'
        );
        insert c;
        return c;
    }

    @IsTest
    static void lowRatingCreatesTaskForQualityLead() {
        Service_Center__c ctr = makeCenter();
        Case c = makeCase(ctr.Id);
        Customer_Feedback__c f = new Customer_Feedback__c(Case__c = c.Id, Rating__c = 1, Comments__c = 'Late');
        insert f;
        System.assertEquals(1, [SELECT COUNT() FROM Task WHERE WhatId = :f.Id AND Priority = 'High']);

        f.Comments__c = 'Still late';
        update f;
        System.assertEquals(1, [SELECT COUNT() FROM Task WHERE WhatId = :f.Id], 'No new task when rating is unchanged');
    }

    @IsTest
    static void goodRatingCreatesNoTask() {
        Service_Center__c ctr = makeCenter();
        Case c = makeCase(ctr.Id);
        Customer_Feedback__c f = new Customer_Feedback__c(Case__c = c.Id, Rating__c = 5);
        insert f;
        System.assertEquals(0, [SELECT COUNT() FROM Task WHERE WhatId = :f.Id]);
    }

    @IsTest
    static void workloadCountsOnlyOpenVisits() {
        Service_Center__c ctr = makeCenter();
        Case c = makeCase(ctr.Id);
        Technician__c t = new Technician__c(Name = 'Arun Test', Service_Center__c = ctr.Id, Skills__c = 'Air Conditioner;Refrigerator', Active__c = true, Status__c = 'Available');
        insert t;
        insert new Service_Visit__c(Case__c = c.Id, Technician__c = t.Id, Status__c = 'Scheduled');
        insert new Service_Visit__c(Case__c = c.Id, Technician__c = t.Id, Status__c = 'Completed');

        TechnicianWorkloadController.Row mine;
        for (TechnicianWorkloadController.Row r : TechnicianWorkloadController.getWorkload()) {
            if (r.technicianId == t.Id) {
                mine = r;
            }
        }
        System.assertNotEquals(null, mine);
        System.assertEquals(1, mine.openVisits);
        System.assertEquals('Light', mine.loadLevel);
        System.assertEquals('Air Conditioner, Refrigerator', mine.skills);
    }

    @IsTest
    static void loadLevelBands() {
        System.assertEquals('Light', TechnicianWorkloadController.levelFor(0));
        System.assertEquals('Moderate', TechnicianWorkloadController.levelFor(2));
        System.assertEquals('Heavy', TechnicianWorkloadController.levelFor(4));
    }
}
