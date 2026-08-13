# Incident Triage 1: Paralegal – Copilot cannot summarise a client NDA in SharePoint

## Summary
Paralegal reports that Copilot says: “I don't have access to that content” when asked to summarise a client NDA stored in SharePoint. The file is in a folder the user has not opened before but was mentioned in a meeting.

## Likely cause (ranked)
1. permissions/access boundary
2. inherited or stale SharePoint permissions
3. sensitivity label restriction
4. data indexing lag
5. genuine Copilot fault

## Fastest check
Check whether the paralegal has actual access to the exact SharePoint file and folder, including inherited permissions, site permissions, and whether the folder was granted access through a broader group or legacy structure.

## Is this actually a Copilot bug?
No.

Justification: The user has a clear access message from Copilot and the file is in a folder the user may not have opened previously. This is strongly consistent with an access boundary or inherited permissions issue, not a product fault. If the file is visible in SharePoint itself, the issue is likely a mismatch between what the user can click and what Copilot is permitted to index or read.

## Suggested response
- Confirm the user can access the NDA normally in SharePoint.
- Check if access was inherited through a SharePoint group or legacy folder permissions.
- Review whether the file or folder has a sensitivity label or restricted access rule.
- If a legitimate need exists, request the correct permission or site owner approval and re-test.

## Immediate support action
- Review site, folder, and file permissions for the NDA location.
- Confirm whether the permission path is inherited from an older site model.
- If newly granted access is required, document the approval and retest Copilot.

---

## End-user communication for this ticket

Dear colleague,

Thanks for raising this. The most likely reason is that Copilot is seeing the file through the same access rules as your Microsoft 365 permissions, and the file may not be available to your account in the way you expect.

This can happen when access is inherited from a site or folder, or when the file is in a location that has never been opened before by your account. In some cases, the content may also be protected by a sensitivity label or a more restricted access model.

What to do next:
1. Open the NDA directly in SharePoint to confirm whether you can access it normally.
2. If it opens normally, let us know and we can check whether the issue is a permissions or indexing mismatch.
3. If it does not open, speak to the site owner or team lead to confirm the correct access rights.
4. If the file is sensitive, remember that Copilot will follow the same security rules as your normal Microsoft 365 access.

This is usually an access or content protection issue rather than a Copilot defect. We will review the SharePoint access model and confirm the correct path for you.

Thank you for flagging this.
