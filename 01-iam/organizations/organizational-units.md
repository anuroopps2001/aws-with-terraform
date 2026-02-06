# AWS Organizations – Environment & Account Structure

## Purpose
This document explains how **AWS Organizations** is used to manage
**multiple environments (Dev / Test / Prod)** and **multiple applications**
in a single company.

It clarifies:
- What OUs are
- What AWS accounts are
- Where environments actually live
- A practical, scalable structure

---

## Core Concepts (No Confusion Version)

### AWS Organization
- Top-level container
- Used for **billing, governance, and policy enforcement**
- Created once per company

### Organizational Unit (OU)
- Logical **grouping of AWS accounts**
- Used to apply **Service Control Policies (SCPs)**
- Cannot contain resources
- Cannot run workloads

### AWS Account
- **Actual environment container**
- Holds VPCs, EC2, EKS, RDS, IAM, etc.
- Strong isolation boundary

> **Key rule:**  
> Environments live in **accounts**, not in OUs.

---

## High-Level Structure

AWS Organization
├── Dev-OU
├── Test-OU
└── Prod-OU



- OUs separate **governance by environment**
- Policies differ between Dev, Test, and Prod

---

## Production OU – Multiple Applications

Prod-OU
├── prod-app1-account
├── prod-app2-account
└── prod-shared-account

### Why this model is used
- App isolation (blast radius control)
- Clear ownership (one app = one account)
- Clean billing
- Easier security audits

---

## What Goes Inside an Application Account

Example: `prod-app1-account`

prod-app1-account
├── VPC
│ ├── Public Subnets
│ └── Private Subnets
├── Compute
│ ├── EC2 / EKS / ECS
├── Data
│ ├── RDS / DynamoDB
├── IAM
│ ├── App-specific roles
│ └── CI/CD deployment roles
└── Monitoring
├── CloudWatch
└── App-level alarms


**Rule:**  
Only resources related to **that application** live here.

---

## Shared Production Account

Example: `prod-shared-account`

Used for **centralized services**, not app workloads.

prod-shared-account
├── Central Logging
│ ├── CloudTrail
│ ├── AWS Config
├── Security
│ ├── GuardDuty
│ ├── Security Hub
├── Networking (optional)
│ ├── Transit Gateway
│ └── Shared VPC components
└── CI/CD Tooling
├── Shared ECR
└── Pipeline infrastructure



---

## Non-Production Example (Dev OU)

Dev-OU
├── dev-app1-account
├── dev-app2-account
└── dev-shared-account



- Same structure as Prod
- **Looser SCPs**
- Faster iteration
- Lower blast-risk tolerance

---

## Service Control Policies (SCPs)

### Prod-OU SCP examples
- Deny `iam:*Delete*`
- Deny public S3 buckets
- Deny root user actions
- Restrict regions

### Dev-OU SCP examples
- Allow experimentation
- Fewer restrictions
- Still block dangerous global actions

> SCPs apply at **OU level** and flow down to all accounts inside.

---

## What AWS Organizations Does NOT Do

- ❌ Does not create VPCs
- ❌ Does not deploy applications
- ❌ Does not manage environments directly

That is handled by:
- Terraform / CloudFormation
- CI/CD pipelines
- IAM roles
- Application configuration

---

## Design Rules (Hard Truths)

- OUs are for **governance**, not workloads
- Accounts are for **environments**
- One account per app per env is **best practice**
- One OU per environment is **common and sane**
- Overusing OUs leads to policy sprawl

---

## Minimal vs Enterprise Setup

### Minimal (learning / small team)
Org
└── Single Account


### Professional / Enterprise
Org
├── Dev-OU
│ └── Multiple dev accounts
├── Test-OU
│ └── Multiple test accounts
└── Prod-OU
└── Multiple prod accounts



---

## Final One-Line Summary

> **AWS Organizations manages accounts.  
> OUs group accounts for policy.  
> Environments live inside accounts.**


# AWS Organizations – Complete Account & Access Flow (End to End)

## Objective
Describe the **correct and secure flow** for:
- Creating an admin user in the management account
- Creating new AWS accounts using AWS Organizations
- Accessing those new accounts correctly
- Avoiding root-user misuse

This document reflects **real-world AWS best practices**.

---

## Core Concepts (Must Be Clear)

| Term | Meaning |
|---|---|
| Management Account | The first/root account of the AWS Organization |
| Member Account | Any account created inside the Organization |
| Root User | Emergency-only user of an AWS account |
| IAM User | Human identity (legacy, limited use) |
| IAM Role | Temporary access mechanism (recommended) |
| OrganizationAccountAccessRole | Default admin role in member accounts |

---

## STEP 1: Management Account – Initial Setup (ONE TIME)

### 1.1 Login as Root (Once)
- Log in to the **management account root user**
- This is required **only for initial setup**

### 1.2 Create an Admin IAM User (or enable SSO)
Create an IAM user:
- Name: `org-admin`
- Permissions: `AdministratorAccess`
- Enable MFA

> After this step, **STOP using the root user**.

### 1.3 Secure Root User
- Enable MFA
- Do NOT create access keys
- Do NOT use root for daily work

From now on:
> You always log in as `org-admin` (or an SSO user)

---

## STEP 2: Enable AWS Organizations

From the management account (logged in as `org-admin`):
- Enable **AWS Organizations**
- The management account becomes the org root

No workloads should run here.

---

## STEP 3: Create Organizational Units (OUs)

Example structure:
Root
├── Dev-OU
├── Test-OU
└── Prod-OU


Notes:
- OUs are **only folders**
- OUs hold **accounts**
- OUs are where **SCPs** are attached
- OUs never contain resources

---

## STEP 4: Create a New AWS Account (Member Account)

From the management account (`org-admin`):

Example:
- Account name: `prod-app1-account`
- Parent OU: `Prod-OU`
- Root email: unique and reachable

### What AWS does automatically
- Creates the new AWS account
- Links billing to the organization
- Places the account in `Prod-OU`
- Creates the following role in the new account:

*OrganizationAccountAccessRole*

This role:
- Has `AdministratorAccess`
- Trusts the management account

Account state transitions from `CREATING` → `ACTIVE`.

---

## STEP 5: New Account Root User (ONE TIME ONLY)

AWS sends an email for the new account.

Login as the **new account root user only to**:
- Set the root password
- Enable MFA
- Verify contact details

❌ Do NOT deploy resources  
❌ Do NOT create access keys  
❌ Do NOT use root for daily work  

Root is now locked away.

---

## STEP 6: How You ACTUALLY Access the New Account (KEY STEP)

You do **NOT** log in to the new account directly.

### Correct Access Flow
1. Log in to the **management account** as `org-admin`
2. Click **Switch Role**
3. Enter:
   - Account ID: `prod-app1-account`
   - Role name: `OrganizationAccountAccessRole`
4. Switch

You are now working **inside the new account** with admin privileges.

- No password for the new account
- No root login involved

---

## STEP 7: IAM Users in Member Accounts?

### Default Answer: ❌ NO

Do NOT create IAM users in member accounts for humans.

Instead:
- Keep users centralized (SSO or management account)
- Use **IAM roles** in member accounts

### What to create in member accounts
Roles such as:
- `AdminRole`
- `ReadOnlyRole`
- `CICDRole`

These roles are assumed by:
- SSO users
- Management account IAM users
- CI/CD systems

IAM users in member accounts are **legacy and discouraged**.

---

## STEP 8: Daily Operating Model

You
↓ login
Management Account (IAM / SSO user)
↓ assume role
Member Account (Admin / CICD role)
↓
AWS Resources (VPC, EC2, EKS, RDS, etc.)


You log in **once** and switch roles as needed.

---

## What NOT To Do (Critical)

❌ Log in to each account with root  
❌ Create IAM users in every account  
❌ Share credentials  
❌ Use root for Terraform or CLI  

These practices defeat AWS Organizations entirely.

---

## Security Model Summary

| Component | Purpose |
|---|---|
| Root User | Emergency only |
| IAM User / SSO | Human authentication |
| IAM Role | Actual permissions |
| AWS Organizations | Account & policy management |

---

## Final Summary (One Line)

> **Create users once in the management account.  
> Create accounts in OUs.  
> Access all accounts by switching roles.  
> Root is never part of daily work.**
