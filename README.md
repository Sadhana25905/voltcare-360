# VoltCare 360 — Service Cloud project

Warranty-aware service management for an electrical-appliance company (air conditioners, washing machines, refrigerators), built on Salesforce Service Cloud (Developer Edition, API 62.0).

Author: Sadhana, EEE, St. Joseph's College of Engineering.

## What it does
1. Logs a customer Case and routes it to the right service centre queue by customer state.
2. Checks warranty (12 months from purchase) and decides free vs billable service.
3. Auto-assigns a technician (right centre, right skill, fewest open visits) when a Service Visit is created.
4. Records spare parts used, blocks over-use of stock, and raises a Task when stock falls to the reorder level.
5. Calculates the service charge: 0 under warranty, otherwise Rs 500 visit fee + parts cost.
6. Handles goodwill requests with approvals: up to Rs 15,000 to the Center Manager, above that to the Head of Service.
7. Blocks closing a Case that still has open visits; on close, asks for customer feedback; low ratings (1-2) raise a High Task for the Quality Lead.
8. Shows technician workload (LWC tab), six reports and an Executive Dashboard.

## Documents
| File | Contents |
|---|---|
| docs/Data_Model.md | Objects, fields, relationships, validation rules |
| docs/Process_Flow.md | Automation: flows, triggers, approvals, rules |
| docs/Security_Model.md | Roles, permission sets, queues, sharing |
| docs/User_Guide.md | Step-by-step for each persona |
| docs/Deployment_Guide.md | Deploy, test, assign users, troubleshooting |
| docs/UAT_Checklist.md | 16 user acceptance tests and their status |

## Quick deploy
    sf org login web --alias voltcare
    sf project deploy start --source-dir force-app --target-org voltcare --test-level RunSpecifiedTests --tests VoltCareApexTests --tests FeedbackAndWorkloadTests --tests VoltCareFlowTests

## Project layout
force-app/main/default: objects, classes (Apex), triggers, flows, lwc, approvalProcesses, workflows, permissionsets, roles, queues, groups, sharingRules, layouts, tabs, reportTypes, reports, dashboards.

## Known limitation
The Close Case button in the Case page did not open for the author's org view. Close cases with the CLI command in the User Guide (or the standard Status field edit).
