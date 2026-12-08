# Process Flow and Automation

## End-to-end journey
Case created -> routed to centre queue -> warranty/billing set -> Service Visit created -> technician auto-assigned -> parts recorded (stock checked) -> visit completed -> Case closed (blocked if visits open) -> feedback Task -> feedback rating -> low rating alert.
Goodwill branch: agent enters Goodwill Amount and submits for approval at any time before closure.

## Automation inventory
| Name | Type | Trigger | Behaviour |
|---|---|---|---|
| Route_Case_To_Service_Center | Record-triggered Flow (before save) | Case create | Maps Customer State to centre queue and Service_Center__c; sets warranty/billing fields |
| Block_Case_Close_With_Open_Visits | Record-triggered Flow (before save) | Case Status -> Closed | Fails the save if any visit is not Completed/Cancelled |
| Request_Customer_Feedback | Record-triggered Flow (after save) | Case Status -> Closed | Creates a Task asking for customer feedback |
| ServiceVisitTrigger + TechnicianAssigner | Apex | Visit before insert | Default status Scheduled; picks active technician at the Case's centre with the product skill and fewest open visits |
| PartUsageTrigger + StockGuard | Apex | Part Usage before insert/update | Rejects quantity above available stock |
| PartUsageTrigger + LowStockAlerts | Apex | Part Usage after insert/update | Creates Task for inventory clerk when stock <= reorder level |
| CustomerFeedbackTrigger + FeedbackAlerts | Apex | Feedback insert | Rating <= 2 creates High Task for Quality Lead (falls back to current user if none assigned) |
| Goodwill_Approval_Manager | Approval process | Goodwill > 0 and <= 15,000 | Approver: Center Manager (Test User A); updates Goodwill_Status__c |
| Goodwill_Approval_Head | Approval process | Goodwill > 15,000 | Approver: Head of Service (admin user) |
| TechnicianWorkloadController + technicianWorkload LWC | Apex + LWC | Technician Workload tab | Open visits per technician, load Light / Moderate (2+) / Heavy (4+) |

## Business rules
- Warranty: 12 months from purchase date, all products.
- Billing: free under warranty; otherwise Rs 500 + parts cost.
- Critical case = High priority; shared read-only to Quality Team.
- Goodwill limit: Rs 15,000 for Center Manager.

## Reporting
Reports folder VoltCare Reports: Open Cases by Service Center, Warranty vs Billable Cases, Goodwill Requests by Status, Open Visits by Technician, Low Stock Spare Parts, Customer Feedback Ratings. VoltCare Executive Dashboard shows all six.
