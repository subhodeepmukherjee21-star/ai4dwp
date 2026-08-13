# Microsoft 365 Copilot Support Triage for Finance and M365 Scenarios

This triage guidance is written for DWP-style support handling. For each ticket, the likely cause is ranked from most probable to least probable, using only causes suggested by the ticket text. Default to non-Copilot issues unless the evidence genuinely rules them out. Treat a genuine Copilot bug as a last resort.

---

## 1) Finance lead: Copilot won't summarise the Q3 board pack in SharePoint. "It's right there, I can see it myself."

Likely cause (ranked):
1. permissions/access boundary
2. data indexing lag
3. sensitivity label restriction
4. genuine Copilot fault

Fastest check:
- Confirm whether the user has direct or inherited access to the exact SharePoint file and library, and whether it is in a site they can access in the same way they can see it in SharePoint.

Is this actually a Copilot bug?:
- No.
- Justification: The user can see the file themselves, which strongly suggests the issue is likely about how Copilot indexes or is permitted to access the content rather than a Copilot defect. The wording points to a boundary mismatch or indexing delay rather than a service outage.

---

## 2) New hire (started yesterday): Copilot in Outlook seems to know nothing about my recent emails.

Likely cause (ranked):
1. data indexing lag
2. license/client prerequisite issue
3. permissions/access boundary
4. genuine Copilot fault

Fastest check:
- Check whether the user's mailbox is fully indexed and whether the account is licensed and signed in correctly to Exchange/Outlook with a supported client.

Is this actually a Copilot bug?:
- Unclear.
- Justification: A brand-new user with recent emails may simply not have completed indexing or may not yet have proper licensing/client readiness. This is more likely than a Copilot software bug, but without checking indexing or licence status it is not definitively ruled out.

---

## 3) HR manager: Asked Copilot in Word to pull data from a sensitive salary review spreadsheet, got "I don't have access to that content."

Likely cause (ranked):
1. sensitivity label restriction
2. permissions/access boundary
3. data indexing lag
4. genuine Copilot fault

Fastest check:
- Verify whether the spreadsheet has a sensitivity label or access restriction that the user does not meet, and whether the file is actually accessible to them in SharePoint/OneDrive.

Is this actually a Copilot bug?:
- No.
- Justification: The exact error text indicates Copilot is enforcing content access boundaries, which is consistent with sensitivity labels or permissions enforcement rather than a service defect. This is a governance and document protection issue, not a Copilot defect.

---

## 4) Sales rep: Copilot in Teams can't find a client contract that was shared with her via a guest link from another org.

Likely cause (ranked):
1. guest/external sharing limitation
2. permissions/access boundary
3. data indexing lag
4. genuine Copilot fault

Fastest check:
- Confirm whether the contract is available to the user through the guest relationship and whether the external sharing or access path is valid and discoverable by Copilot.

Is this actually a Copilot bug?:
- No.
- Justification: The fact that the file was shared via a guest link from another organisation strongly suggests a guest/external access limitation or a trust boundary issue. Copilot is unlikely to be the root cause unless the external file is otherwise fully accessible and indexed.

---

## 5) IT admin: Copilot suddenly stopped working for the whole Finance team this morning, was fine yesterday.

Likely cause (ranked):
1. license/client prerequisite issue
2. genuine Copilot fault
3. data indexing lag
4. permissions/access boundary

Fastest check:
- Check whether the Copilot add-on license or required Microsoft 365 Apps/client prerequisites have changed or failed for the affected users, and whether any recent policy or assignment updates occurred.

Is this actually a Copilot bug?:
- Unclear.
- Justification: A sudden, widespread team outage is a genuine service or policy incident possibility, but the most probable first checks are licensing or client configuration changes because those can break access for multiple users at once. It is not a default Copilot bug until those are ruled out.

---

## 6) Manager: Copilot found and summarised a file I don't remember ever opening, from a folder I forgot I had access to.

Likely cause (ranked):
1. permissions/access boundary
2. data indexing lag
3. genuine Copilot fault

Fastest check:
- Check the actual SharePoint/OneDrive permissions on the folder and confirm whether the manager has inherited access through a group or site membership they did not realise existed.

Is this actually a Copilot bug?:
- No.
- Justification: This is classic evidence of an inherited or broader-than-expected permission boundary, not a defect in the Copilot engine. Copilot is reflecting content the user can access; the key issue is the underlying access model.

---

## 7) Analyst: Copilot gives generic answers, doesn't seem to use any of our internal SharePoint content at all.

Likely cause (ranked):
1. data indexing lag
2. permissions/access boundary
3. license/client prerequisite issue
4. genuine Copilot fault

Fastest check:
- Confirm whether the relevant SharePoint sites and files are indexed and accessible to the user, and whether the user has the correct data access to the source content.

Is this actually a Copilot bug?:
- Unclear.
- Justification: Generic responses are often caused by indexing delay, incomplete access, or content not being discoverable by the service. A genuine Copilot defect is possible but not the first assumption; the issue is more likely in the content readiness layer.

---

## 8) Executive assistant: Copilot in Outlook can't see a shared mailbox's calendar that I manage on behalf of my director.

Likely cause (ranked):
1. permissions/access boundary
2. license/client prerequisite issue
3. genuine Copilot fault
4. data indexing lag

Fastest check:
- Confirm whether the executive assistant has the correct delegated permissions to the shared mailbox calendar and whether the account is recognised as having access in Outlook/Exchange.

Is this actually a Copilot bug?:
- No.
- Justification: The most likely issue is delegated mailbox access permissions, not a Copilot problem. Copilot can only work with data the user and the mailbox access model permit. This does not sound like a service fault.

---

## Summary of triage principle

Default to non-Copilot causes unless the evidence points to a true service fault. The tickets most strongly pointing to underlying access, permissions, indexing, or environment readiness issues are:

- Ticket 1: SharePoint summary blocked despite visible file
- Ticket 3: explicit access denial due to sensitivity label or permission boundary
- Ticket 4: guest external access limitation
- Ticket 6: inherited permission exposure
- Ticket 8: delegated permissions on shared mailbox

A genuine Copilot bug should remain an end-of-checklist conclusion, not a first guess.
