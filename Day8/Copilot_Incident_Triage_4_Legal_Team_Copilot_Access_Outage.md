# Incident Triage 4: Legal Team – Copilot access stopped for all users this morning

## Summary
All 40 people on the Legal team lost Copilot access this morning after it worked fine all last week.

## Likely cause (ranked)
1. license/client prerequisite issue
2. genuine Copilot fault
3. permissions/access boundary
4. data indexing lag

## Fastest check
Check whether any recent policy, licensing, or app configuration changes affected the Legal team, especially Copilot add-on assignments, Microsoft 365 Apps version, and user sign-in status.

## Is this actually a Copilot bug?
Unclear.

Justification: The issue affects a whole team at once and started suddenly, which raises the possibility of a service or configuration incident. However, the most likely first checks are changes in licensing, admin configuration, or client readiness, because these can impact many users at once and often do not require a product fault. A genuine Copilot bug remains possible but should not be assumed first.

## Suggested response
- Review Copilot add-on assignment for all 40 users.
- Check whether any licensing changes or Entra ID updates were made overnight.
- Validate the M365 Apps version and sign-in status on affected devices.
- Confirm there has not been a tenant-wide policy or Conditional Access change affecting access.

## Immediate support action
- Run a tenant-level check for Copilot licence assignment and active service status.
- Compare last week’s config with today’s state.
- Check for app or identity issues affecting the whole group.
- If no policy issue is found, escalate as a possible service incident.

---

## End-user communication for this ticket

Hi team,

We are seeing a sudden issue affecting Copilot for multiple people in the Legal team. We know this started this morning and that it was working normally last week.

The most common cause of a sudden team-wide issue is a licensing, account, or application configuration change rather than a problem with the documents themselves. We are checking those first, because they can affect many users at the same time.

What to do next:
1. Please confirm whether you are still signed in to Microsoft 365 and whether you can access your normal work files.
2. If you are still able to open files normally, this supports a Copilot access or licensing issue rather than a document problem.
3. If several people are affected, please report it with the time the issue began and whether it affects email, Word, or Teams.

We are reviewing the licensing and configuration state across the Legal team and will update you as soon as we know whether this is a service issue or a setup change.

Thank you for your patience while we investigate.
