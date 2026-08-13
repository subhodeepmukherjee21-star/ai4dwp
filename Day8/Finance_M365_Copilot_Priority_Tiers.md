# Microsoft 365 Copilot Prioritisation for Finance

## Context

This Finance department has approximately 200 users, Microsoft 365 E5 licensing, and no Copilot add-on assigned yet. The environment includes payroll, board packs, M&A materials, and client financial data. The SharePoint and OneDrive estate was inherited from a 2019 migration and has not been fully audited. Because of this, the permission model and oversharing risk are materially more important than the more straightforward licensing and client readiness checks.

---

## 1) MUST complete before rollout (blocking)

These items should be treated as deployment blockers. If any item remains unresolved, the department should not be enabled for Copilot.

### A. SharePoint and OneDrive permissions and oversharing audit

[ ] Export the full permission inventory for all Finance SharePoint sites and libraries.
[ ] Identify inherited permissions and direct access still attached to libraries, folders, or files from the 2019 migration.
[ ] Review all legacy SharePoint groups and nested memberships for business need and owner accountability.
[ ] Remove or narrow broad access grants such as All Employees, legacy Finance groups, or outdated migration groups.
[ ] Confirm that payroll, board packs, M&A, and client financial sites are not exposed beyond the minimum required audience.
[ ] Review and remove stale sharing links, Anyone links, and anonymous links.
[ ] Check OneDrive for unapproved sharing, broad folder access, or stale external links.
[ ] Validate that site permissions align to the least-privilege model and current Finance role structure.
[ ] Require sign-off from Finance data owners, SharePoint admin, and security for each high-risk site.
[ ] Block Copilot enablement on any site that still has unmanaged inherited permissions or high-risk oversharing.

### Why this is MUST tier

This is the highest-risk issue in a Finance context because Copilot can surface or summarise information that users are already authorised to access. If the underlying permission model is broad, stale, or inherited incorrectly, Copilot will amplify exposure rather than just expose it. In a department handling payroll, board materials, M&A documents, and client financial data, the data sensitivity is not comparable to a general business team. A broad or stale permission model creates direct risk of:

- accidental disclosure of confidential financial information to users who should not see it;
- unauthorised summarisation of sensitive board or client docs;
- propagation of overshared links and stale external access that was never properly closed down;
- a governance failure that cannot be reversed quickly once Copilot is live.

The permissions backlog is therefore not a minor pre-check. It is the primary control against data exposure and a true deployment gate.

### B. Sensitivity labelling and DLP readiness

[ ] Confirm labels exist for payroll, board materials, M&A records, and client financial data.
[ ] Confirm labels are applied to high-risk files and libraries.
[ ] Review DLP and enforcement rules for sensitive Finance content.
[ ] Ensure end users understand how to label and protect high-sensitivity documents.
[ ] Confirm blocked or restricted content is not exposed to incorrect audiences.

### C. Identity and MFA readiness

[ ] Confirm all Finance users have valid Entra ID accounts and are in the correct groups.
[ ] Enforce MFA for all users in scope.
[ ] Apply strong controls for privileged and finance admin accounts.
[ ] Review Conditional Access and device compliance requirements.
[ ] Remove stale or orphaned accounts with access to Finance content.

### D. Deployment sign-off and staged rollout decision

[ ] Obtain sign-off from IT, security, and Finance ownership before enabling Copilot.
[ ] Approve a limited pilot scope for only low-risk, reviewed content.
[ ] Record exceptions and blocked sites with owner and remediation date.

---

## 2) SHOULD complete before rollout (high risk if skipped)

These are important but do not present the same immediate data exposure risk as the permission model if they are incomplete.

### A. Licensing readiness

[ ] Confirm all users are assigned Microsoft 365 E5 or another eligible license.
[ ] Confirm the Copilot add-on is assigned only to approved users.
[ ] Create and validate a target user list and exclusion list.
[ ] Record assignments in a deployment log.

### Why this is in SHOULD tier

Licensing is operationally necessary and should be validated before rollout, but it is comparatively easier to verify and less likely to create a data exposure event by itself. It is a control to ensure access is legitimate, not a direct safeguard of sensitive content handling.

### B. Microsoft 365 Apps client version readiness

[ ] Verify supported Microsoft 365 Apps versions for all finance workstations.
[ ] Ensure devices are on supported Windows versions and current patch levels.
[ ] Confirm Teams, Word, Excel, PowerPoint, Outlook, and OneDrive clients are updated.
[ ] Remove unsupported or unmanaged Office builds.

### Why this is in SHOULD tier

Client version checks are important for feature compatibility and security, but they are not the primary risk driver for this scenario. An outdated client may cause adoption issues or reduced functionality, but it does not inherently create a permissions or oversharing problem in the same way a weak SharePoint permission model does.

### C. End-user communications and enablement

[ ] Send a short guidance pack covering what Copilot can and cannot do.
[ ] Provide examples of approved finance scenarios and restricted ones.
[ ] Publish a user FAQ and escalation route.
[ ] Train champions and confirm rollout communications are sent before enablement.

### Why this is in SHOULD tier

User readiness is essential for adoption and safe use, but the direct business risk from a lack of communication is lower than the risk from misconfigured access. It should be completed before rollout, but it is not usually a blocker if a small number of users still need clarification after initial enablement.

---

## 3) CAN complete during or after rollout (lower risk)

These tasks can be completed after the department is enabled, provided the core governance controls are in place.

### A. Optimisation and refinement of rollout scope

[ ] Expand Copilot access gradually from pilot to wider Finance group.
[ ] Review usage patterns and refine content access for business units.
[ ] Add or remove based on user role and business need.

### B. Further governance hardening and documentation

[ ] Refine group structures and permissions after initial adoption.
[ ] Add more explicit controls for departmental content areas.
[ ] Improve user guidance and support workflows based on real usage feedback.

### C. Post-deployment reporting

[ ] Review Copilot usage and adoption for Finance users.
[ ] Capture user feedback and operational concerns.
[ ] Document lessons learned for future controlled expansion.

---

## Final decision for this Finance department

The permissions and oversharing audit belongs in the MUST tier because it is the highest-impact control in a highly sensitive environment with a legacy access model and data sets that include payroll, board materials, M&A files, and client financial content. Licensing and client version checks are necessary and should be completed, but they are comparatively straightforward and do not materially increase data exposure risk if they are missed in isolation.

In this context, the primary question is not whether Copilot can be assigned; it is whether the underlying content can be safely accessed and governed. Until the SharePoint and OneDrive estate has been reviewed and oversharing risks removed or formally controlled, Copilot rollout should be held back.

---

## Sign-off recommendation

[ ] Permission and oversharing review complete and signed off
[ ] SharePoint and OneDrive access model approved
[ ] Security and Finance data owners agree to rollout
[ ] Pilot cohort approved only after all MUST items are closed
