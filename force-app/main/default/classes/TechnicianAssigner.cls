/**
 * Picks a technician for new Service Visits: same service centre as the Case,
 * has the Case's product skill, and has the fewest open visits.
 */
public without sharing class TechnicianAssigner {
    private static final Set<String> CLOSED_STATUSES = new Set<String>{ 'Completed', 'Cancelled' };

    public static void assign(List<Service_Visit__c> visits) {
        List<Service_Visit__c> todo = new List<Service_Visit__c>();
        Set<Id> caseIds = new Set<Id>();
        for (Service_Visit__c v : visits) {
            if (v.Status__c == null) {
                v.Status__c = 'Scheduled';
            }
            if (v.Technician__c == null && v.Case__c != null) {
                todo.add(v);
                caseIds.add(v.Case__c);
            }
        }
        if (todo.isEmpty()) {
            return;
        }

        Map<Id, Case> cases = new Map<Id, Case>(
            [SELECT Id, Service_Center__c, Product_Category__c FROM Case WHERE Id IN :caseIds]
        );
        Set<Id> centerIds = new Set<Id>();
        for (Case c : cases.values()) {
            if (c.Service_Center__c != null) {
                centerIds.add(c.Service_Center__c);
            }
        }
        if (centerIds.isEmpty()) {
            return;
        }

        List<Technician__c> techs = [
            SELECT Id, Name, Service_Center__c, Skills__c
            FROM Technician__c
            WHERE Service_Center__c IN :centerIds AND Active__c = true AND Status__c = 'Available'
            ORDER BY Name, Id
        ];
        if (techs.isEmpty()) {
            return;
        }

        Map<Id, Integer> load = new Map<Id, Integer>();
        for (Technician__c t : techs) {
            load.put(t.Id, 0);
        }
        for (AggregateResult ar : [
            SELECT Technician__c tid, COUNT(Id) cnt
            FROM Service_Visit__c
            WHERE Technician__c IN :load.keySet() AND Status__c NOT IN :CLOSED_STATUSES
            GROUP BY Technician__c
        ]) {
            load.put((Id) ar.get('tid'), (Integer) ar.get('cnt'));
        }

        for (Service_Visit__c v : todo) {
            Case c = cases.get(v.Case__c);
            if (c == null || c.Service_Center__c == null) {
                continue;
            }
            Technician__c best = null;
            for (Technician__c t : techs) {
                if (t.Service_Center__c != c.Service_Center__c) {
                    continue;
                }
                if (!hasSkill(t.Skills__c, c.Product_Category__c)) {
                    continue;
                }
                if (best == null || load.get(t.Id) < load.get(best.Id)) {
                    best = t;
                }
            }
            if (best != null) {
                v.Technician__c = best.Id;
                load.put(best.Id, load.get(best.Id) + 1);
            }
        }
    }

    @TestVisible
    private static Boolean hasSkill(String skills, String product) {
        if (String.isBlank(product)) {
            return true;
        }
        if (String.isBlank(skills)) {
            return false;
        }
        return new Set<String>(skills.split(';')).contains(product);
    }
}
