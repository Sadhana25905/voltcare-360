// Run after the Stage 11b deploy: manually share one Texas case with Test User A (Read).
List<User> us = [SELECT Id FROM User WHERE Name LIKE 'Test User A%' LIMIT 1];
List<Case> cs = [SELECT Id, CaseNumber FROM Case WHERE Service_Center__r.State__c = 'Texas' LIMIT 1];
if (us.isEmpty() || cs.isEmpty()) {
    System.debug('Nothing shared: user found = ' + !us.isEmpty() + ', Texas case found = ' + !cs.isEmpty());
} else {
    insert new CaseShare(CaseId = cs[0].Id, UserOrGroupId = us[0].Id, CaseAccessLevel = 'Read', RowCause = 'Manual');
    System.debug('Shared case ' + cs[0].CaseNumber + ' with Test User A');
}
