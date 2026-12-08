/**
 * Feeds the Technician Workload screen: open visits per active technician.
 * Runs without sharing so counts are complete; access is limited through
 * permission sets (Center Manager, Regional Manager, admin).
 */
public without sharing class TechnicianWorkloadController {
    private static final Set<String> CLOSED_STATUSES = new Set<String>{ 'Completed', 'Cancelled' };

    public class Row {
        @AuraEnabled public Id technicianId;
        @AuraEnabled public String name;
        @AuraEnabled public String serviceCenter;
        @AuraEnabled public String skills;
        @AuraEnabled public Integer openVisits;
        @AuraEnabled public String loadLevel;
    }

    @AuraEnabled(cacheable=true)
    public static List<Row> getWorkload() {
        List<Technician__c> techs = [
            SELECT Id, Name, Skills__c, Service_Center__r.Name
            FROM Technician__c
            WHERE Active__c = true
            ORDER BY Name
            LIMIT 200
        ];
        Map<Id, Integer> counts = new Map<Id, Integer>();
        for (AggregateResult ar : [
            SELECT Technician__c tid, COUNT(Id) cnt
            FROM Service_Visit__c
            WHERE Technician__c IN :techs AND Status__c NOT IN :CLOSED_STATUSES
            GROUP BY Technician__c
        ]) {
            counts.put((Id) ar.get('tid'), (Integer) ar.get('cnt'));
        }

        List<Row> rows = new List<Row>();
        for (Technician__c t : techs) {
            Row r = new Row();
            r.technicianId = t.Id;
            r.name = t.Name;
            r.serviceCenter = t.Service_Center__r == null ? null : t.Service_Center__r.Name;
            r.skills = t.Skills__c == null ? null : t.Skills__c.replace(';', ', ');
            r.openVisits = counts.containsKey(t.Id) ? counts.get(t.Id) : 0;
            r.loadLevel = levelFor(r.openVisits);
            rows.add(r);
        }
        return rows;
    }

    @TestVisible
    private static String levelFor(Integer openVisits) {
        if (openVisits >= 4) {
            return 'Heavy';
        }
        if (openVisits >= 2) {
            return 'Moderate';
        }
        return 'Light';
    }
}
