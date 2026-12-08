@IsTest
private class VoltCareApexTests {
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

    private static Technician__c makeTech(Id centerId, String name, String skills) {
        Technician__c t = new Technician__c(Name = name, Service_Center__c = centerId, Skills__c = skills, Active__c = true, Status__c = 'Available');
        insert t;
        return t;
    }

    private static Spare_Part__c makePart(String code, Decimal opening, Decimal reorder) {
        Spare_Part__c sp = new Spare_Part__c(
            Name = 'Capacitor ' + code, Part_Code__c = code, Product_Category__c = 'Air Conditioner',
            Unit_Price__c = 100, Opening_Stock__c = opening, Reorder_Level__c = reorder
        );
        insert sp;
        return sp;
    }

    @IsTest
    static void assignsLeastLoadedTechnicianWithSkill() {
        Service_Center__c ctr = makeCenter();
        Case c = makeCase(ctr.Id);
        Technician__c arun = makeTech(ctr.Id, 'Arun', 'Air Conditioner');
        Technician__c bala = makeTech(ctr.Id, 'Bala', 'Air Conditioner;Refrigerator');
        makeTech(ctr.Id, 'Chitra', 'Washing Machine');

        insert new Service_Visit__c(Case__c = c.Id, Technician__c = arun.Id, Status__c = 'Scheduled');

        Service_Visit__c v = new Service_Visit__c(Case__c = c.Id);
        insert v;
        Service_Visit__c saved = [SELECT Technician__c, Status__c FROM Service_Visit__c WHERE Id = :v.Id];
        System.assertEquals(bala.Id, saved.Technician__c, 'Least loaded technician with the skill should be chosen');
        System.assertEquals('Scheduled', saved.Status__c);
    }

    @IsTest
    static void leavesTechnicianEmptyWhenNoSkillMatch() {
        Service_Center__c ctr = makeCenter();
        Case c = makeCase(ctr.Id);
        makeTech(ctr.Id, 'Chitra', 'Washing Machine');

        Service_Visit__c v = new Service_Visit__c(Case__c = c.Id);
        insert v;
        System.assertEquals(null, [SELECT Technician__c FROM Service_Visit__c WHERE Id = :v.Id].Technician__c);
    }

    @IsTest
    static void skillHelperHandlesBlanks() {
        System.assertEquals(true, TechnicianAssigner.hasSkill('Air Conditioner', null));
        System.assertEquals(false, TechnicianAssigner.hasSkill(null, 'Air Conditioner'));
        System.assertEquals(true, TechnicianAssigner.hasSkill('Refrigerator;Air Conditioner', 'Air Conditioner'));
    }

    @IsTest
    static void blocksUsageAboveStockAndCreatesLowStockTask() {
        Service_Center__c ctr = makeCenter();
        Case c = makeCase(ctr.Id);
        Technician__c arun = makeTech(ctr.Id, 'Arun', 'Air Conditioner');
        Service_Visit__c v = new Service_Visit__c(Case__c = c.Id, Technician__c = arun.Id);
        insert v;
        Spare_Part__c sp = makePart('C1', 10, 3);

        Part_Usage__c ok = new Part_Usage__c(Service_Visit__c = v.Id, Spare_Part__c = sp.Id, Quantity__c = 7, Unit_Price__c = 100);
        insert ok;
        System.assertEquals(1, [SELECT COUNT() FROM Task WHERE WhatId = :sp.Id], 'Low stock task expected');

        Part_Usage__c tooMany = new Part_Usage__c(Service_Visit__c = v.Id, Spare_Part__c = sp.Id, Quantity__c = 5, Unit_Price__c = 100);
        Database.SaveResult result = Database.insert(tooMany, false);
        System.assertEquals(false, result.isSuccess());
        System.assert(result.getErrors()[0].getMessage().contains('Not enough stock'));

        ok.Quantity__c = 8;
        update ok;
        System.assertEquals(1, [SELECT COUNT() FROM Task WHERE WhatId = :sp.Id], 'No duplicate alert expected');
    }

    @IsTest
    static void noAlertWhenStockStaysAboveReorderLevel() {
        Service_Center__c ctr = makeCenter();
        Case c = makeCase(ctr.Id);
        Service_Visit__c v = new Service_Visit__c(Case__c = c.Id);
        insert v;
        Spare_Part__c sp = makePart('C2', 10, 3);

        insert new Part_Usage__c(Service_Visit__c = v.Id, Spare_Part__c = sp.Id, Quantity__c = 2, Unit_Price__c = 100);
        System.assertEquals(0, [SELECT COUNT() FROM Task WHERE WhatId = :sp.Id]);
    }
}
