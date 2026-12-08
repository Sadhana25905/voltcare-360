# User Guide

Open the org: `sf org open --target-org voltcare --browser chrome`

## Support Agent
1. Cases tab -> New -> VoltCare Case layout. Fill Subject, Customer State, Product Category, Purchase Date, Priority. Save.
2. Check the Case: owner is the centre queue, Warranty Expiry and Under Warranty are set, Billing Status shows Free or Billable.
3. Related tab -> Service Visits -> New. Leave Technician empty to auto-assign. Pick Visit Date. Save.

## Technician
Open your Service Visits, set Status to In Progress / Completed, add Visit Notes, and add Part Usages (Spare Part + Quantity). If quantity exceeds available stock you get an error showing Available stock.

## Inventory Clerk
Spare Parts tab: maintain Opening Stock, Unit Price, Reorder Level. Open Tasks "Low stock: <part>" and restock by raising Opening Stock.

## Center Manager
- Technician Workload tab: see open visits per technician and load level.
- Approve goodwill requests up to Rs 15,000 via Items to Approve or the link in the approval email / Approval History.

## Goodwill request
On the Case enter Goodwill Amount and Reason, then Submit for Approval. Up to 15,000 goes to the Center Manager, above 15,000 to the Head of Service. Goodwill Status moves Pending -> Approved/Rejected.

## Closing a Case
All visits must be Completed or Cancelled. Edit Status to Closed. If the button does not open, use the terminal (inside the voltcare project folder):

    sf data update record --sobject Case --where "CaseNumber=00001028" --values "Status=Closed" --target-org voltcare

On close a feedback Task is created. Add Customer Feedback (rating 1-5). Ratings 1-2 create a High Task for the Quality Lead.

## Reports and dashboard
Reports tab -> folder VoltCare Reports. Dashboards tab -> VoltCare Executive Dashboard (refresh once per interval; use F5 to reload).
