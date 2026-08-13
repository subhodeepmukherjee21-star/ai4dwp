# Incident Triage 3: Partner – Copilot surfaced a draft settlement from an unrelated matter

## Summary
Partner reports that Copilot surfaced and summarised a draft settlement from a matter they are not assigned to. They did not know they had access to that folder.

## Likely cause (ranked)
1. permissions/access boundary
2. inherited or broad SharePoint access
3. sensitivity label restriction
4. data indexing lag
5. genuine Copilot fault

## Fastest check
Confirm the actual SharePoint permissions on the folder and the site, including inherited access and any legacy group membership that may allow the partner to view content they were not expecting.

## Is this actually a Copilot bug?
No.

Justification: Copilot is surfacing content the user has access to, which strongly indicates an access boundary problem rather than a defect in the AI service. The issue is not that Copilot invented the file; it is that the underlying permissions model is broader or more inherited than expected.

## Suggested response
- Review the folder and site permissions for the draft settlement matter.
- Check whether the partner has inherited access from a broader site or legacy group.
- Confirm current business justification for access and remove or narrow where appropriate.
- If the folder should be restricted, apply the correct access model before further use.

## Immediate support action
- Audit the site and folder permission inheritance.
- Check for broad or outdated group access.
- Confirm whether the matter is meant to be restricted to a smaller audience.
- Capture the area as a high-risk permissions review item.

---

## End-user communication for this ticket

Hi,

Thank you for flagging this. Based on what you have described, this appears to be a permissions issue rather than a problem with Copilot itself.

Copilot is only able to find and summarise content that your Microsoft 365 account can already access. If a folder or document is showing up unexpectedly, it usually means there is broader or inherited access in the SharePoint site than expected.

What to do next:
1. Please let us know whether you are able to access that folder normally in SharePoint.
2. If you should not have access, we will review the site and folder permissions.
3. If the folder was shared accidentally or inherited incorrectly, we will narrow the access and record the issue.

This is not a sign that Copilot is generating content from nowhere. In this case, the most likely issue is an access model problem that needs to be reviewed.

We will investigate the folder permissions and update you once the review is complete.
