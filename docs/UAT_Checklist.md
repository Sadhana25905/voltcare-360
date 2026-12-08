# VoltCare 360: User Acceptance Test Checklist

Tick each row after you have tested it in the org. "Tested" rows were already checked during the build.

## Support Agent (Head of Service account)
| # | Test | Expected result | Status |
|---|------|-----------------|--------|
| 1 | Create a Case with Customer State Telangana, Product Category Air Conditioner, Purchase Date within 12 months | Owner becomes Telangana Service Queue, Service Center is Hyderabad Centre, Billing Status "Free - Under Warranty" | Tested |
| 2 | Create a Case with Purchase Date older than 12 months | Billing Status "Billable" | Tested |
| 3 | Add a Service Visit with no technician | Technician with the product skill and fewest open visits is assigned, Status Scheduled | Tested |
| 4 | Try to close a Case while a visit is Scheduled | Error: Complete or cancel all service visits | Tested |
| 5 | Complete the visit, then close the Case | Case closes, a "Collect customer feedback" Task is created | Tested |
| 6 | Add a Customer Feedback with rating 1 | A "Low rating" Task is created for the Quality Lead | Tested |

## Technician (Test User B)
| # | Test | Expected result | Status |
|---|------|-----------------|--------|
| 7 | Log in as Test User B and open Service Visits | Can see and edit visits, cannot delete | Tested 6 Dec (can see and edit; delete not tried) |
| 8 | Add a Part Usage above available stock | Error: Not enough stock | Tested |

## Inventory Clerk (Test User C)
| # | Test | Expected result | Status |
|---|------|-----------------|--------|
| 9 | Use parts until stock reaches the reorder level | Task "Low stock: <part>" owned by the clerk | Tested |
| 10 | Log in as Test User C and open Spare Parts | Can create and edit spare parts | Tested 6 Dec (can see and edit; create not tried) |

## Center Manager and Regional Manager (Test User A)
| # | Test | Expected result | Status |
|---|------|-----------------|--------|
| 11 | Goodwill amount up to 15,000, submit for approval | Request goes to the Center Manager, Goodwill Status Pending then Approved | Tested |
| 12 | Goodwill amount above 15,000, submit for approval | Request goes to the Head of Service, then Approved | Tested |
| 13 | Open the Technician Workload tab | Shows each active technician with open visits and load level | Tested |
| 14 | Log in as Test User A and open a Case from another state | Cannot see cases outside the allowed centre queue | Partly tested 6 Dec (sees the open Telangana case; no open case from another state existed to compare) |

## Reports and Dashboard
| # | Test | Expected result | Status |
|---|------|-----------------|--------|
| 15 | Open VoltCare Executive Dashboard | Six charts load with data | Tested |
| 16 | Open each report in the VoltCare Reports folder | All six open without errors | Tested 6 Dec (all open; Open Service Visits by Technician is empty when no visit is open, and showed the new visit once one existed) |
