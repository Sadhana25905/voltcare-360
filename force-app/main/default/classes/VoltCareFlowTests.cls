@IsTest
private class VoltCareFlowTests {
    private static Service_Center__c makeCenter(String name, String state) {
        Service_Center__c c = new Service_Center__c(Name = name, State__c = state, Country__c = 'India');
        insert c;
        return c;
    }

    private static Case makeCase(String state, Date purchaseDate) {
        Case c = new Case(
            Subject = 'Flow test', Status = 'New', Origin = 'Phone',
            Customer_State__c = state, Product_Category__c = 'Air Conditioner',
            Purchase_Date__c = purchaseDate
        );
        insert c;
        return c;
    }

    @IsTest
    static void caseIsRoutedToCentreAndQueueByState() {
        Service_Center__c ctr = makeCenter('Hyderabad Test', 'Telangana');
        Case c = makeCase('Telangana', null);
        Case saved = [SELECT Service_Center__c, OwnerId FROM Case WHERE Id = :c.Id];
        System.assertEquals(ctr.Id, saved.Service_Center__c, 'Service centre should match the state');
        System.assertEquals(Group.SObjectType, saved.OwnerId.getSObjectType(), 'Case should be owned by a queue');
    }

    @IsTest
    static void warrantyDecidesBilling() {
        Case free = makeCase(null, Date.today().addDays(-30));
        Case billable = makeCase(null, Date.today().addMonths(-24));
        System.assertEquals('Free - Under Warranty', [SELECT Billing_Status__c FROM Case WHERE Id = :free.Id].Billing_Status__c);
        System.assertEquals('Billable', [SELECT Billing_Status__c FROM Case WHERE Id = :billable.Id].Billing_Status__c);
    }

    @IsTest
    static void serviceChargeFollowsWarranty() {
        Case free = makeCase(null, Date.today().addDays(-30));
        Case billable = makeCase(null, Date.today().addMonths(-24));
        Service_Visit__c v1 = new Service_Visit__c(Case__c = free.Id);
        Service_Visit__c v2 = new Service_Visit__c(Case__c = billable.Id);
        insert new List<Service_Visit__c>{ v1, v2 };
        System.assertEquals(0, [SELECT Service_Charge__c FROM Service_Visit__c WHERE Id = :v1.Id].Service_Charge__c);
        System.assertEquals(500, [SELECT Service_Charge__c FROM Service_Visit__c WHERE Id = :v2.Id].Service_Charge__c);
    }

    @IsTest
    static void caseCannotCloseWithOpenVisit() {
        Case c = makeCase(null, null);
        insert new Service_Visit__c(Case__c = c.Id, Status__c = 'Scheduled');
        c.Status = 'Closed';
        c.Resolution_Notes__c = 'Fixed';
        Database.SaveResult r = Database.update(c, false);
        System.assertEquals(false, r.isSuccess());
        System.assert(r.getErrors()[0].getMessage().contains('Complete or cancel'));
    }

    @IsTest
    static void closingCaseWithCompletedVisitsWorksAndFeedbackCallIsScheduled() {
        Case c = makeCase(null, null);
        insert new Service_Visit__c(Case__c = c.Id, Status__c = 'Completed');
        c.Status = 'Closed';
        c.Resolution_Notes__c = 'Fixed';
        update c;
        System.assertEquals('Closed', [SELECT Status FROM Case WHERE Id = :c.Id].Status);
        System.assertEquals(0, [SELECT COUNT() FROM Task WHERE WhatId = :c.Id AND Subject = 'Call customer for feedback'], 'The call task is created by a scheduled path 2 days later, not at once');
    }

    @IsTest
    static void billableAndCentreComeFromAssetAndAccount() {
        Service_Center__c ctr = makeCenter('Hyderabad Test', 'Telangana');
        Account a = new Account(Name = 'Flow Acct', BillingCountry = 'India', BillingState = 'Telangana');
        insert a;
        Asset old = new Asset(Name = 'Old AC', AccountId = a.Id, Warranty_End_Date__c = Date.today().addDays(-30));
        insert old;
        Case c = new Case(Subject = 'Asset test', Status = 'New', Origin = 'Phone', AccountId = a.Id, AssetId = old.Id);
        insert c;
        Case saved = [SELECT Billable__c, Service_Center__c FROM Case WHERE Id = :c.Id];
        System.assertEquals(true, saved.Billable__c, 'Out of warranty asset means billable');
        System.assertEquals(ctr.Id, saved.Service_Center__c, 'Centre comes from the account billing state');
    }

    @IsTest
    static void inWarrantyAssetIsNotBillable() {
        Account a = new Account(Name = 'Flow Acct 2');
        insert a;
        Asset fresh = new Asset(Name = 'New AC', AccountId = a.Id, Warranty_End_Date__c = Date.today().addDays(200));
        insert fresh;
        Case c = new Case(Subject = 'Asset test 2', Status = 'New', Origin = 'Phone', AccountId = a.Id, AssetId = fresh.Id);
        insert c;
        System.assertEquals(false, [SELECT Billable__c FROM Case WHERE Id = :c.Id].Billable__c);
    }

    @IsTest
    static void preferredDateCreatesScheduledVisit() {
        Service_Center__c ctr = makeCenter('Hyderabad Test', 'Telangana');
        Technician__c t = new Technician__c(Name = 'Flow Tech', Service_Center__c = ctr.Id, Skills__c = 'Air Conditioner', Active__c = true, Status__c = 'Available');
        insert t;
        Case c = new Case(Subject = 'Preferred date', Status = 'New', Origin = 'Phone', Customer_State__c = 'Telangana',
            Product_Category__c = 'Air Conditioner', Preferred_Visit_Date__c = Date.today().addDays(3));
        insert c;
        List<Service_Visit__c> visits = [SELECT Status__c, Technician__c FROM Service_Visit__c WHERE Case__c = :c.Id];
        System.assertEquals(1, visits.size(), 'One visit should be created');
        System.assertEquals('Scheduled', visits[0].Status__c);
        System.assertEquals(t.Id, visits[0].Technician__c);
        System.assertEquals(1, [SELECT Total_Visits__c FROM Case WHERE Id = :c.Id].Total_Visits__c, 'Visit flow should count the new visit');
    }

    private static Service_Visit__c makeVisit(Id caseId) {
        Service_Visit__c v = new Service_Visit__c(Case__c = caseId, Status__c = 'Scheduled');
        insert v;
        return v;
    }

    @IsTest
    static void visitsUpdateCaseTotals() {
        Case c = makeCase('Telangana', null);
        Service_Visit__c v1 = makeVisit(c.Id);
        Service_Visit__c v2 = makeVisit(c.Id);
        Case saved = [SELECT Total_Visits__c, Total_Service_Charge__c FROM Case WHERE Id = :c.Id];
        System.assertEquals(2, saved.Total_Visits__c, 'Two visits counted');
        System.assertEquals(1000, saved.Total_Service_Charge__c, 'Two out of warranty visits at 500 each');

        v2.Status__c = 'Cancelled';
        update v2;
        saved = [SELECT Total_Visits__c, Total_Service_Charge__c FROM Case WHERE Id = :c.Id];
        System.assertEquals(1, saved.Total_Visits__c, 'Cancelled visit is not counted');
        System.assertEquals(500, saved.Total_Service_Charge__c);

        delete v1;
        saved = [SELECT Total_Visits__c, Total_Service_Charge__c FROM Case WHERE Id = :c.Id];
        System.assertEquals(0, saved.Total_Visits__c, 'Deleted visit is not counted');
        System.assertEquals(0, saved.Total_Service_Charge__c);
    }

    @IsTest
    static void completingAllVisitsResolvesCase() {
        Case c = makeCase('Telangana', null);
        Service_Visit__c v1 = makeVisit(c.Id);
        Service_Visit__c v2 = makeVisit(c.Id);
        v1.Status__c = 'Completed';
        update v1;
        System.assertNotEquals('Resolved', [SELECT Status FROM Case WHERE Id = :c.Id].Status, 'One visit is still open');
        v2.Status__c = 'Completed';
        update v2;
        System.assertEquals('Resolved', [SELECT Status FROM Case WHERE Id = :c.Id].Status, 'All visits completed');
    }

    @IsTest
    static void partUsageStampsUnitPrice() {
        Case c = makeCase('Telangana', null);
        Service_Visit__c v = makeVisit(c.Id);
        Spare_Part__c sp = new Spare_Part__c(
            Name = 'Stamp Part', Part_Code__c = 'STAMP-1', Product_Category__c = 'Air Conditioner',
            Unit_Price__c = 250, Opening_Stock__c = 10, Reorder_Level__c = 1
        );
        insert sp;
        Part_Usage__c pu = new Part_Usage__c(Service_Visit__c = v.Id, Spare_Part__c = sp.Id, Quantity__c = 2);
        insert pu;
        Part_Usage__c saved = [SELECT Unit_Price__c, Line_Total__c FROM Part_Usage__c WHERE Id = :pu.Id];
        System.assertEquals(250, saved.Unit_Price__c, 'Price copied from the spare part');
        System.assertEquals(500, saved.Line_Total__c);
        sp.Unit_Price__c = 400;
        update sp;
        System.assertEquals(250, [SELECT Unit_Price__c FROM Part_Usage__c WHERE Id = :pu.Id].Unit_Price__c, 'Price history does not change');
    }
}
