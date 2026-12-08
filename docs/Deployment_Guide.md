# Deployment Guide

## Prerequisites
VS Code with Salesforce Extension Pack, Salesforce CLI (sf), Developer Edition org authorised as alias `voltcare`. Terminal must be inside the folder containing sfdx-project.json.

## Deploy
1. Validate: `sf project deploy start --source-dir force-app --target-org voltcare --dry-run --test-level RunSpecifiedTests --tests VoltCareApexTests --tests FeedbackAndWorkloadTests --tests VoltCareFlowTests`
2. Deploy: same command without `--dry-run`.
"Metadata API request failed: fetch failed" is a network problem; run it again.

## After deploy (manual setup)
1. Create users A, B, C. Assign roles (Setup > Roles) and permission sets per Security_Model.md.
2. Add apps/tabs: Technician Workload in App Launcher; App Launcher > Items to Approve if you want a queue view.
3. Add sample data: 5 Service Centers, Technicians (with Skills and User), Spare Parts.
4. Approval processes use fixed approver usernames; edit them in Setup > Approval Processes if your usernames differ.
5. Run the UAT checklist.

## Tests
14 Apex tests across VoltCareApexTests (5), FeedbackAndWorkloadTests (4), VoltCareFlowTests (5). Run: `sf apex run test --target-org voltcare --class-names VoltCareApexTests FeedbackAndWorkloadTests VoltCareFlowTests --result-format human --wait 10`

## Troubleshooting
| Symptom | Fix |
|---|---|
| Related lists empty | Add them to the Case page layout and assign layout |
| Items to Approve missing | Use the Approval History step link |
| Dashboard "cannot refresh more than once" | Salesforce limit; reload page |
| Low-rating Task goes to admin | Assign Quality_Lead permission set to a user |

## Stage 9b note
Added an "All" list view and enabled search on the custom objects, so users (for example Test User B) can list all records they have access to, not only Recently Viewed.

## Stage 10 note (data model)
New fields on Account, Asset, Case, Technician, Service Center and Feedback; Technician Status (Available / On Leave); lookup filter on Service Visit technician; help text on every field. After deploy run: `sf apex run --file scripts/apex/stage10_fix.apex --target-org voltcare`.

## Stage 11a note (validation rules)
Five validation rules VR01-VR05 and custom permission Bypass Validation (in VoltCare_Admin). New test class ValidationRuleTests. Deploy with `--tests ValidationRuleTests` added.

## Stage 11b note (security)
OWD: Account/Contact/Case/Feedback Private; Service Centre, Spare Part, Service Visit Public Read Only; Technician and Part Usage Controlled by Parent. New roles (Support Agent / Technician per centre), owner-based rule Telangana Technician -> Karnataka Center Manager, Quality Team rule now uses Priority = Critical, new permission sets Case_Management, Service_Manager, Field_Technician, Inventory_Management and permission set group Center Manager. Spare Part and Part Usage Unit Price made non-required so technicians can be blocked from seeing them. Profiles VoltCare Base / VoltCare Platform Base are cloned in the UI (see chat steps). After deploy run scripts/apex/stage11b_share.apex.

## Stage 11c note
Adds the owner-based sharing rule (Telangana Technician -> Karnataka Center Manager, Read/Write), Quality Team rule on Priority = Critical, and Unit Price field access for Case Management (read) and Inventory Management (edit). Technicians still cannot see Unit Price. Deploy only after the sharing recalculation from Stage 11b has finished.

## Stage 12a note (case flows)
Route_Case_To_Service_Center (before-save, create) now also sets Billable from the Asset warranty and falls back to the Account billing state. New flow Case_After_Save_Create emails the customer the case number and creates a Scheduled visit when Preferred Visit Date is in the future. Three new tests in VoltCareFlowTests.

## Stage 12b note (visit flows)
New flows: Service_Visit_Recalculate_Case (create/update; totals on Case, auto-Resolved when all visits are completed), Service_Visit_Recalculate_On_Delete (before delete), Part_Usage_Stamp_Unit_Price (before-save). Case Status now has a Resolved value (standardValueSets/CaseStatus). Account layout shows Billing Address. Cancelled visits are not counted in the totals. Before-save flows cannot send email, so they have no fault email path. Roll-up changes on the parent do not fire flows, so add parts before completing a visit.

## Stage 12c note (scheduled automation)
Request_Customer_Feedback now uses a scheduled path: 2 days after a Case is Closed it creates the Task "Call customer for feedback", after re-checking the case is still Closed (so a reopened case gets no task). Daily_Low_Stock_Check is a schedule-triggered flow (daily 07:00, first run 2026-12-09) that creates one open "Low stock:" Task per Spare Part for the Inventory Clerk. New quick action Case.Log_Feedback creates a Customer Feedback record on the case. Scheduled paths cannot be run inside Apex tests, so they are demonstrated in the org.

## Stage 12d note (Log Service Request screen flow)
New screen flow Log_Service_Request (US-13) and new Case field Issue_Type__c (picklist dependent on Product Category). Test it from the browser at /flow/Log_Service_Request on the org domain. The utility bar and Contact page placement are done with the console app in Stage 13.
