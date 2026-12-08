# Data Model

## Relationship overview
Case (standard) 1—* Service_Visit__c (lookup) 1—* Part_Usage__c (master-detail) *—1 Spare_Part__c
Case 1—* Customer_Feedback__c
Service_Center__c 1—* Technician__c; Technician__c 1—* Service_Visit__c
Service_Center__c is linked from Case (Service_Center__c lookup).

| Object | Purpose | Key fields |
|---|---|---|
| Service_Center__c | Service centre | State__c, Country__c, Manager__c, Active__c |
| Technician__c | Field engineer | User__c, Service_Center__c, Skills__c (multi-select categories), Active__c |
| Spare_Part__c | Inventory item | Part_Code__c, Product_Category__c, Unit_Price__c, Opening_Stock__c, Reorder_Level__c, Quantity_Used__c (roll-up), Available_Stock__c (formula = opening - used), Low_Stock__c (formula) |
| Service_Visit__c | One visit to a customer | Case__c, Technician__c, Status__c (Scheduled / In Progress / Completed / Cancelled), Visit_Date__c, Visit_Notes__c, Parts_Cost__c (roll-up), Service_Charge__c (formula) |
| Part_Usage__c | Junction: parts used in a visit | Service_Visit__c, Spare_Part__c, Quantity__c, Unit_Price__c, Line_Total__c |
| Customer_Feedback__c | Rating after closure | Case__c, Rating__c (1-5), Comments__c |

## Case custom fields
Customer_State__c, Product_Category__c (Air Conditioner / Washing Machine / Refrigerator), Purchase_Date__c, Warranty_Expiry__c = ADDMONTHS(Purchase_Date__c, 12), Under_Warranty__c, Billing_Status__c, Service_Center__c, Goodwill_Amount__c, Goodwill_Reason__c, Goodwill_Status__c (Not Requested / Pending / Approved / Rejected).

## Formulas
- Service_Charge__c = IF(Case.Under_Warranty__c, 0, 500 + Parts_Cost__c)
- Available_Stock__c = Opening_Stock__c - Quantity_Used__c

## Validation rules
- Part_Usage__c: "Quantity must be greater than zero."
- Customer_Feedback__c: "Enter a rating from 1 to 5."
Further business checks are in Apex/Flow (see Process_Flow.md).
