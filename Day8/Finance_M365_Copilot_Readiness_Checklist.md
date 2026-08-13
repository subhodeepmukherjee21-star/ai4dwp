# Microsoft 365 Copilot Readiness Checklist for Finance Department

Scope: Finance department, approx. 200 users, M365 E5 licensed, Copilot add-on not yet assigned. Data includes payroll, board packs, M&A documents, and client financial data. This checklist is intentionally weighted to permissions and oversharing controls because inherited SharePoint and OneDrive permissions from a 2019 migration have never been fully audited.

## Critical reminder

This is a high-sensitivity environment. Do not enable Copilot for the Finance department until the permissions and oversharing checks below are closed and signed off by IT, security, and the Finance data owners.

---

## 1) Licensing prerequisites

[ ] Confirm all users in scope are assigned Microsoft 365 E5 or an equivalent eligible license for Copilot.
[ ] Confirm Microsoft 365 Copilot add-on is assigned to the target user group only after the readiness review is complete.
[ ] Confirm the tenant has Microsoft 365 Apps for enterprise, SharePoint Online, OneDrive for Business, Teams, Exchange Online, Entra ID, and Purview features enabled.
[ ] Confirm the correct admin roles are in place for deployment and governance: Global Admin, SharePoint Admin, Teams Admin, Entra ID Admin, Security Admin, and Compliance Admin as required.
[ ] Confirm there is a documented assignment list for the ~200 Finance users and a separate exclusion list for any users not eligible for Copilot.
[ ] Confirm licensing assignment is reviewed against workforce changes and leavers for the last 90 days.
[ ] Record evidence of licensing checks in a deployment log with owner and date.

Owner: IT / M365 admin
Evidence: licence report, group assignment report, screenshot of tenant licensing summary

---

## 2) Microsoft 365 Apps client version requirements

[ ] Confirm all Finance users are on supported Microsoft 365 Apps builds for Windows, not legacy Office installations.
[ ] Ensure Microsoft 365 Apps is installed from the Microsoft 365 subscription; remove standalone or older Office versions where applicable.
[ ] Confirm devices are on supported Windows 10/11 with the latest cumulative updates and security patches.
[ ] Validate Microsoft 365 Apps is on Current Channel or Monthly Enterprise Channel, with updates enabled.
[ ] Check that Word, Excel, PowerPoint, Outlook, Teams, and OneDrive sync/client components are all updated to a supported version.
[ ] Confirm the client has required identity integration and sign-in support for Entra ID with MFA.
[ ] Confirm no users are operating on unmanaged or personal devices for finance content access.
[ ] Document exceptions and remediation owner for any unsupported devices.

Minimum standard to apply before go-live:
- Microsoft 365 Apps for Enterprise current supported version
- Current Channel or Monthly Enterprise Channel recommended
- Updated Windows 10/11 with modern management

Owner: Endpoint engineering / IT operations
Evidence: device inventory, patch status, M365 client version report

---

## 3) Identity and MFA readiness

[ ] Confirm all Finance users have a valid Entra ID account and are in the correct security groups.
[ ] Enforce MFA for all users in scope; confirm no exceptions remain for privileged or finance accounts.
[ ] Confirm phishing-resistant authentication or at least strong MFA is enforced for privileged finance/admin accounts.
[ ] Review user account lifecycle and role separation for Finance and IT administrators.
[ ] Check that shared mailboxes, service accounts, and automation accounts are not incorrectly assigned Copilot licensing or access to user data.
[ ] Validate Conditional Access policy for finance endpoints and managed devices, including location, device compliance, and sign-in risk controls.
[ ] Ensure Self-Service Password Reset (SSPR) is enabled and user education is complete.
[ ] Confirm there are no orphaned or stale accounts in Finance groups with inherited access.
[ ] Record account exceptions and remediation actions before production enablement.

Owner: Identity / security
Evidence: Entra ID sign-in report, MFA status report, Conditional Access configuration

---

## 4) SharePoint and OneDrive permissions and oversharing checks (HIGHEST PRIORITY)

This section must be completed and approved before user enablement. In this Finance environment, this is the primary risk area and should be treated as a pre-requisite gate, not a standard housekeeping task.

### 4.1 Governance gate: no rollout without sign-off

[ ] Appoint a Finance data owner, a SharePoint administrator, and a security owner to jointly review the site permissions model.
[ ] Confirm a formal permission review is underway for all Finance-related SharePoint sites, document libraries, and OneDrive accounts that may be exposed to Copilot.
[ ] Treat any site with payroll, board packs, M&A, client financial data, or highly sensitive unstructured data as a P0 site requiring manual review.
[ ] Obtain sign-off from the Finance leadership sponsor and security lead before any Copilot activation.
[ ] Record the sign-off evidence in the readiness pack and escalate unresolved issues to the steering group.

### 4.2 Permission review for inherited SharePoint permissions

[ ] Export the current permission inventory for every Finance SharePoint site and library, including unique permissions, site owners, and access groups.
[ ] Review all sites that were inherited from the 2019 migration for direct permissions still attached to libraries, folders, or files.
[ ] Identify and document any broad access groups such as All Employees, Finance Team, Everyone, or legacy migration groups still granting access.
[ ] Review whether permissions were granted by inheritance from a parent site without a current business justification.
[ ] Confirm that each group has a documented owner and purpose; remove or narrow any stale or redundant groups.
[ ] Check for orphaned SharePoint groups with no active owner or purpose.
[ ] Review whether users have access due to nested group membership without explicit approval.
[ ] Confirm that payroll, board, and client data sites are not open to wider company groups than necessary.
[ ] Remove or reduce direct access for users who no longer need the data after the migration review.
[ ] Verify that site permissions match the least-privilege principle and current finance role-based access model.

### 4.3 Oversharing and external exposure checks

[ ] Review all SharePoint and OneDrive sharing settings for Finance sites and libraries.
[ ] Validate that external sharing is restricted to approved scenarios only and is not enabled broadly for finance content.
[ ] Search for existing Anyone links, anonymous links, or broad sharing invitations on payroll, board packs, or M&A files.
[ ] Remove stale sharing links that are no longer required, especially for documents with client or payroll data.
[ ] Check default sharing settings to ensure they do not allow oversharing by default.
[ ] Review OneDrive personal libraries for unapproved sharing links and broad folder access.
[ ] Confirm there are no open folders or highly sensitive files available via email links or copied URLs without permission.
[ ] Validate that links are restricted to People in your organisation or to named users only where required.
[ ] Confirm that any shareable content is covered by explicit business approval and owner accountability.

### 4.4 Site-by-site risk validation for Copilot readiness

[ ] Review each highly sensitive site in the following categories and classify them as approved, restricted, or blocked for Copilot:
  - Payroll data
  - Board packs and board materials
  - M&A due diligence and transaction files
  - Client financial data
  - Management accounting and treasury data
[ ] For each higher-risk site, document the current permission model, who owns it, and whether it requires remediation before enablement.
[ ] Block Copilot enablement for any site that still has unmanaged inherited permissions or broad access.
[ ] Create a remediation backlog with owners and target dates for each blocked site.
[ ] Require a separate approval from security before re-enabling Copilot on any site previously blocked.

### 4.5 Required controls to close before rollout

[ ] Review and reduce explicit access to the minimum required user set for each finance site.
[ ] Remove or replace legacy groups with role-based permissions aligned to current management structure.
[ ] Ensure highly sensitive libraries have explicit access control and no broad inheritance from the parent site.
[ ] Confirm no finance user has access to content outside their business area without a documented requirement.
[ ] Validate that the access model has been reviewed by the data owner for each high-risk library.
[ ] Capture the signed-off permission matrix and attach it to the readiness package.

Priority decision gate:
- If any P0 share or license issue remains unresolved, Copilot enablement is deferred.
- No exceptions for payroll, board, M&A, or client financial data libraries until they pass the manual review.

Owner: SharePoint admin + security + finance data owners
Evidence: permission export, sharing report, screenshot of site-level permissions, sign-off record

---

## 5) Sensitivity labelling and data protection readiness

[ ] Confirm a sensitivity labelling policy exists for Finance data classes, with labels aligned to payroll, board, client financial, and M&A data.
[ ] Apply and validate labels for high-risk content libraries and documents.
[ ] Confirm default labels are in place where appropriate for finance content creation and storage.
[ ] Review auto-labelling rules for Pay, Board Packs, and other high-risk document classes.
[ ] Validate that encrypted, protected documents still allow the required business workflow without creating access dead ends.
[ ] Confirm watermarking, encryption, and access restrictions are enforced where appropriate.
[ ] Review DLP policies for financial documents and sensitive data patterns.
[ ] Ensure end users understand how to label documents correctly and when to escalate to the data owner.
[ ] Confirm that labelled content is not treated as broadly shareable without the correct access approval.

Owner: Purview / security / data governance
Evidence: labelling policy screenshots, DLP reports, label tests, document classification sample

---

## 6) End-user communications and enablement

[ ] Prepare a communication to Finance users explaining what Copilot is, what it is not, and what data it can access.
[ ] Include guidance for handling payroll, board, M&A, and client financial information with explicit caution.
[ ] Explain the boundary between approved business data and restricted content; make it clear that users must not paste or upload sensitive data into unapproved tools or prompts.
[ ] Provide short, role-based examples for finance tasks such as meeting recaps, summarising financial updates, drafting communications, and searching for approved policy content.
[ ] Publish a user-ready FAQ covering: access, prompts, shared documents, labeling, and data handling.
[ ] Identify and train a small set of department champions who can support user questions during rollout.
[ ] Publish the targeted enablement date after all high-priority issues are resolved.
[ ] Provide a feedback and escalation route for data access concerns, suspected oversharing, or security questions.
[ ] Confirm the communication includes the expectation that users will report odd document access or unusual sharing behaviour immediately.

Owner: Change lead / communications / IT enablement
Evidence: user comms pack, FAQ, training schedule, champion list

---

## 7) Go-live decision checklist

Use this as the final sign-off gate before enabling Copilot for Finance users.

[ ] All 200 users have valid licensing records and approved assignment list.
[ ] All devices meet client version requirements.
[ ] MFA and Entra ID controls are verified for all users.
[ ] All P0 SharePoint/OneDrive permission reviews are complete.
[ ] All overshared links and broad-access permissions have been remediated or formally risk-assessed.
[ ] Payroll, board, M&A, and client financial sites are approved for use or explicitly blocked.
[ ] Sensitivity labels and DLP controls are validated.
[ ] End-user communications and training are issued and acknowledged.
[ ] Security and data owners have signed off the deployment.
[ ] Rollout is staged and limited initially to approved pilot users, with post-deployment review.

---

## 8) Recommended deployment model for this Finance department

For a high-sensitivity Finance department, the safest model is:
- start with a small pilot group of approved users only;
- include clearly scoped business-critical document libraries that have already passed permission review;
- block all high-risk libraries until the access model is cleaned and recorded;
- monitor first-week usage and access patterns with security oversight;
- expand only after documented sign-off and no open high-risk findings remain.

This is the preferred path because inherited permissions and legacy migration issues can otherwise create exposure far beyond the Copilot feature itself.

---

## 9) Sign-off summary

Prepared by: [Insert name]
Date: [Insert date]
Department: Finance
Approvals:
- IT / M365 admin: [ ]
- Security: [ ]
- Finance data owner: [ ]
- Business sponsor: [ ]

Final decision:
- [ ] Approved for rollout
- [ ] Deferred pending permission remediation
- [ ] Rejected pending governance review
