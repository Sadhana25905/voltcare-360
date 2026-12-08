@IsTest
private class ValidationRuleTests {
    private static User makeUser(Boolean withBypass) {
        Profile p = [SELECT Id FROM Profile WHERE Name = 'Standard User' LIMIT 1];
        String key = String.valueOf(Math.abs(Crypto.getRandomInteger()));
        User u = new User(LastName = 'Vr' + key, Alias = 'vr' + key.left(5), Email = 'vr' + key + '@example.com',
            Username = 'vr' + key + '@voltcare.test', ProfileId = p.Id, TimeZoneSidKey = 'Asia/Kolkata',
            LocaleSidKey = 'en_IN', EmailEncodingKey = 'UTF-8', LanguageLocaleKey = 'en_US');
        insert u;
        if (withBypass) {
            PermissionSet ps = new PermissionSet(Name = 'VrBypassTest', Label = 'VrBypassTest');
            insert ps;
            Id cpId = [SELECT Id FROM CustomPermission WHERE DeveloperName = 'Bypass_Validation' LIMIT 1].Id;
            insert new SetupEntityAccess(ParentId = ps.Id, SetupEntityId = cpId);
            insert new PermissionSetAssignment(AssigneeId = u.Id, PermissionSetId = ps.Id);
        }
        return u;
    }

    private static Service_Center__c makeCenter(String name) {
        Service_Center__c c = new Service_Center__c(Name = name, State__c = 'Telangana', Country__c = 'India');
        insert c;
        return c;
    }

    private static Case makeCase(Id centerId) {
        Case c = new Case(Subject = 'VR test', Status = 'New', Origin = 'Phone', Service_Center__c = centerId, Product_Category__c = 'Air Conditioner');
        insert c;
        return c;
    }

    private static Technician__c makeTech(Id centerId) {
        Technician__c t = new Technician__c(Name = 'VR Tech', Service_Center__c = centerId, Skills__c = 'Air Conditioner', Active__c = true, Status__c = 'Available');
        insert t;
        return t;
    }

    @IsTest
    static void vr01CloseNeedsResolutionNotes() {
        User u = makeUser(false);
        System.runAs(u) {
            Case c = makeCase(makeCenter('VR1').Id);
            c.Status = 'Closed';
            Database.SaveResult r = Database.update(c, false);
            System.assertEquals(false, r.isSuccess());
            System.assert(r.getErrors()[0].getMessage().contains('Resolution Notes'));
            c.Resolution_Notes__c = 'Replaced capacitor';
            System.assertEquals(true, Database.update(c, false).isSuccess());
        }
    }

    @IsTest
    static void vr02VisitCannotBeInThePast() {
        User u = makeUser(false);
        System.runAs(u) {
            Service_Center__c ctr = makeCenter('VR2');
            Case c = makeCase(ctr.Id);
            Technician__c t = makeTech(ctr.Id);
            Service_Visit__c past = new Service_Visit__c(Case__c = c.Id, Technician__c = t.Id, Visit_Date__c = System.now().addDays(-1));
            System.assertEquals(false, Database.insert(past, false).isSuccess());
            Service_Visit__c future = new Service_Visit__c(Case__c = c.Id, Technician__c = t.Id, Visit_Date__c = System.now().addDays(1));
            System.assertEquals(true, Database.insert(future, false).isSuccess());
        }
    }

    @IsTest
    static void vr03TechnicianMustBelongToCaseCentre() {
        User u = makeUser(false);
        System.runAs(u) {
            Case c = makeCase(makeCenter('VR3a').Id);
            Technician__c other = makeTech(makeCenter('VR3b').Id);
            Service_Visit__c v = new Service_Visit__c(Case__c = c.Id, Technician__c = other.Id);
            Database.SaveResult r = Database.insert(v, false);
            System.assertEquals(false, r.isSuccess());
            System.assert(r.getErrors()[0].getMessage().contains('service centre'));
        }
    }

    @IsTest
    static void vr04MobileMustMatchCountry() {
        User u = makeUser(false);
        System.runAs(u) {
            Contact bad = new Contact(LastName = 'A', MailingCountry = 'India', MobilePhone = '1234567890');
            System.assertEquals(false, Database.insert(bad, false).isSuccess());
            Contact good = new Contact(LastName = 'B', MailingCountry = 'India', MobilePhone = '9876543210');
            System.assertEquals(true, Database.insert(good, false).isSuccess());
            Contact us = new Contact(LastName = 'C', MailingCountry = 'United States', MobilePhone = '5551234567');
            System.assertEquals(true, Database.insert(us, false).isSuccess());
            Contact usBad = new Contact(LastName = 'D', MailingCountry = 'United States', MobilePhone = '55512');
            System.assertEquals(false, Database.insert(usBad, false).isSuccess());
        }
    }

    @IsTest
    static void vr05GoodwillOnlyOutOfWarrantyAndCapped() {
        User u = makeUser(false);
        System.runAs(u) {
            Account a = new Account(Name = 'VR Acct');
            insert a;
            Asset out = new Asset(Name = 'Old AC', AccountId = a.Id, Warranty_End_Date__c = Date.today().addDays(-30));
            insert out;
            Asset inW = new Asset(Name = 'New AC', AccountId = a.Id, Warranty_End_Date__c = Date.today().addDays(300));
            insert inW;
            Case noAsset = new Case(Subject = 'g1', Status = 'New', Origin = 'Phone', Goodwill_Amount__c = 1000);
            System.assertEquals(false, Database.insert(noAsset, false).isSuccess());
            Case inWarranty = new Case(Subject = 'g2', Status = 'New', Origin = 'Phone', AssetId = inW.Id, Goodwill_Amount__c = 1000);
            System.assertEquals(false, Database.insert(inWarranty, false).isSuccess());
            Case tooHigh = new Case(Subject = 'g3', Status = 'New', Origin = 'Phone', AssetId = out.Id, Goodwill_Amount__c = 25000);
            System.assertEquals(false, Database.insert(tooHigh, false).isSuccess());
            Case ok = new Case(Subject = 'g4', Status = 'New', Origin = 'Phone', AssetId = out.Id, Goodwill_Amount__c = 1000);
            System.assertEquals(true, Database.insert(ok, false).isSuccess());
        }
    }

    @IsTest
    static void bypassPermissionSkipsRules() {
        User u = makeUser(true);
        System.runAs(u) {
            Service_Center__c ctr = makeCenter('VRB');
            Case c = makeCase(ctr.Id);
            Technician__c t = makeTech(ctr.Id);
            Service_Visit__c past = new Service_Visit__c(Case__c = c.Id, Technician__c = t.Id, Visit_Date__c = System.now().addDays(-1));
            System.assertEquals(true, Database.insert(past, false).isSuccess());
            Contact bad = new Contact(LastName = 'Z', MailingCountry = 'India', MobilePhone = '12345');
            System.assertEquals(true, Database.insert(bad, false).isSuccess());
        }
    }
}
