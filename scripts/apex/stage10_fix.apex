// Run once after the Stage 10 deploy: existing technicians become Available.
List<Technician__c> techs = [SELECT Id, Status__c FROM Technician__c WHERE Status__c = null];
for (Technician__c t : techs) { t.Status__c = 'Available'; }
update techs;
System.debug('Technicians updated: ' + techs.size());
