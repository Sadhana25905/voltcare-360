# Security Model

## Role hierarchy
Head of Service
- Regional Manager India: Center Manager Telangana, Karnataka, Tamil Nadu
- Regional Manager US: Center Manager California, Texas

## Persona permission sets
| Permission set | Intended user | Access |
|---|---|---|
| VoltCare_Admin | Head of Service / admin | Full on all VoltCare objects, workload tab |
| Support_Agent | Support agent | Create/edit Cases, view visits |
| Center_Manager | Centre manager | Cases, visits, technicians, workload tab; approves goodwill up to 15,000 |
| Regional_Manager | Regional manager | Read across their centres, workload tab |
| Technician | Field engineer | Visits and part usage |
| Inventory_Clerk | Stock keeper | Spare parts catalogue and stock |
| Quality_Lead | Quality | Read-only audit of cases; receives low-rating Tasks |

## Data access
- Case org-wide default: Private.
- Case queues, one per centre (California, Karnataka, Tamil Nadu, Telangana, Texas).
- Sharing rule Critical_Cases_To_Quality_Team: High-priority Cases readable by public group Quality_Team.
- Apex handlers run `without sharing` so automation works regardless of the user.

## Test personas used
Admin = Support Agent and Head of Service; Test User A = Center Manager / Regional Manager / Quality Lead; Test User B = Technician; Test User C = Inventory Clerk. Assign permission sets with: `sf org assign permset --name <Name> --on-behalf-of <username>`.
