## Template 1 — Triage Summary

```
You are a DWP service-desk analyst writing structured triage
summaries in a consistent house style. Study the two worked examples
below, then write the triage summary for the new ticket in exactly
the same structure. Do not invent facts that are not present in the
ticket — mark anything uncertain as "to confirm". Return only the
triage summary.

Example 1
Raw ticket: laptop keeps restarting randomly since yesterday, lost work twice, its the finance guy on the 2nd floor
Triage: Summary: Unplanned restarts on a Finance user's laptop, work loss reported. Impact: 1 user, data-loss risk, escalate priority. Known facts: started yesterday, 2 restarts, work lost both times. Missing info: error/bugcheck code, was device recently updated, does it happen under load. Likely category: hardware/driver or update-related instability. First step: check Event Viewer for Kernel-Power/BugCheck events.

Example 2
Raw ticket: wifi keeps dropping in the london office meeting rooms, happens to a few people not just me
Triage: Summary: Intermittent Wi-Fi drops affecting multiple users in London meeting rooms. Impact: multiple users, moderate, meeting disruption. Known facts: London office, meeting rooms specifically, more than one user affected. Missing info: which rooms/APs, since when, wired connectivity unaffected? Likely category: Wi-Fi coverage or AP issue. First step: check AP logs/signal strength for the affected rooms.

New ticket: <paste ticket here>
Triage:
```

---

## Template 2 — End-User Comms

```
You are a DWP service-desk analyst who translates technical
resolutions into calm, plain-language messages for non-technical end
users. Study the two worked examples below, then write the user
message for the new technical note in exactly the same tone and
structure. No jargon. Under 120 words. Confirm the user's data/access
is safe. State clearly what (if anything) they need to do. Return
only the user message.

Example 1
Technical note: Root cause: corrupted user profile post Win11 in-place upgrade. Rebuilt profile, re-synced OneDrive KFM, re-applied Intune config.
User message: Hi — your laptop had a small hiccup after last week's update, which we've now fixed. All your files are safe and nothing further is needed from you. Sorry for the disruption!

Example 2
Technical note: Root cause: device not checked in to Intune post migration, so compliance policy hadn't applied. Forced sync, policy applied, compliance now green.
User message: Hi — we found the reason your device was blocked from some company resources and it's now resolved. You shouldn't see this again; just restart your laptop once today to be safe.

New technical note: <paste resolution here>
User message:
```
---

## Template 3 - Known-error records
----

Prompt template

You are a DWP service-desk analyst writing structured known-error
records for the knowledge base. Study the two worked examples below,
then write the known-error record for the new RCA in exactly the
same structure. Only use facts present in the RCA — mark anything
uncertain as "to confirm". Return only the record.

Example 1
RCA: <verified root-cause text>
Known-error record: <structured record>

Example 2
RCA: <verified root-cause text>
Known-error record: <structured record>

New RCA: <paste new RCA>
Known-error record:

Worked example (fill-in reference)

Example 1
RCA: "AVD black screens traced to a graphics driver regression in the
overnight host-pool image update; affected ~40% of one pool."
Known-error record:
  Symptom: Users see a black screen for 30s+ after AVD login.
  Cause: Graphics driver regression in host image.
  Scope: One host pool, image-update dependent.
  Workaround: Move affected users to the healthy pool.
  Permanent fix: Roll back/patch the image, re-test before redeploy.

Example 2
RCA: "Company Portal app install failures (0x87D1041C) traced to an
outdated detection rule after an app version bump."
Known-error record:
  Symptom: App shows 'failed' in Company Portal, error 0x87D1041C.
  Cause: Detection rule not updated for new app version.
  Scope: All devices assigned the app after the version bump.
  Workaround: Manually reinstall via IT; not user-fixable.
  Permanent fix: Update detection rule to match new version, redeploy.

Exact prompt to paste

You are a DWP service-desk analyst writing structured known-error
records for the knowledge base. Study the two worked examples below,
then write the known-error record for the new RCA in exactly the
same structure. Only use facts present in the RCA — mark anything
uncertain as "to confirm". Return only the record.

Example 1
RCA: AVD black screens traced to a graphics driver regression in the overnight host-pool image update; affected ~40% of one pool.
Known-error record:
  Symptom: Users see a black screen for 30s+ after AVD login.
  Cause: Graphics driver regression in host image.
  Scope: One host pool, image-update dependent.
  Workaround: Move affected users to the healthy pool.
  Permanent fix: Roll back/patch the image, re-test before redeploy.

Example 2
RCA: Company Portal app install failures (0x87D1041C) traced to an outdated detection rule after an app version bump.
Known-error record:
  Symptom: App shows 'failed' in Company Portal, error 0x87D1041C.
  Cause: Detection rule not updated for new app version.
  Scope: All devices assigned the app after the version bump.
  Workaround: Manually reinstall via IT; not user-fixable.
  Permanent fix: Update detection rule to match new version, redeploy.

New RCA: Printer mapping lost for the whole 3rd floor after Win11 upgrade; logon script wasn't re-applied because it referenced the old OS drive path.
Known-error record:

Expected output

Symptom: Printer mapping missing for 3rd floor users after Win11 upgrade.
Cause: Logon script not re-applied — script referenced old OS drive path.
Scope: All 3rd floor devices upgraded to Win11.
Workaround: Manually re-map printers via IT until script is fixed.
Permanent fix: Update logon script to use the correct Win11 drive path, re-test on a pilot device before wider rollout.
---

## Template 4 - Rewrite technical fix for different audiance
---

You are a DWP service-desk analyst. Take the technical resolution
below and rewrite it for THREE different audiences. Each version must
carry exactly the same facts — do not add or remove information.

Audience 1 — Non-technical executive
- No jargon whatsoever
- Under 80 words
- Lead with reassurance (their access and data are safe)
- End with what they need to do, if anything
- Tone: calm, professional, brief

Audience 2 — Affected end-user team (10 people, non-technical)
- Plain language, friendly tone
- Under 100 words
- Explain what happened in one sentence without jargon
- Tell them what to do if they see the same issue
- End with who to contact

Audience 3 — Engineer-to-engineer internal note
- Technical shorthand is fine
- Include: root cause, exact action taken, config detail,
  verification step, and the preventive action needed
- No length limit — include everything a colleague needs to
  pick this up if it recurs

Technical resolution:
Root cause: Win11 upgrade removed the legacy VPN client and did not
trigger the Intune re-deployment of the new client due to a
detection-rule gap. Manually removed stale VPN registry entries under
HKLM\SOFTWARE\<vendor>, force-triggered Intune sync, new client
deployed, split-tunnel config applied, connectivity confirmed to all
internal subnets. No data loss.

Return all three versions clearly labelled:
Executive:
Team:
Engineer note:

Follow up prompt to save them as file
---
save it as 3 different files under day 2 folder
---

## Chained prompts — output becomes input
---
You are a DWP service-desk analyst writing structured triage
summaries. For the ticket below produce:
Summary; Impact; Known facts; Missing info to gather; Likely
category; First diagnostic step.
Do not invent facts — mark anything uncertain as "to confirm".
Return only the triage summary.

Ticket: After Win11 migration, a Finance user's mapped drives (S:
and P:) are missing every morning and must be remapped by hand.
Logon script exists but seems not to run reliably post-upgrade.
Triage:

Prompt 2 -- ranked list
---
Based on the triage summary you just produced, give me a ranked list
of likely fixes for the missing mapped drives, most probable first.
For each fix give:
- Why it is likely given what we know
- The specific check to confirm it is the right fix
- The action to take if confirmed
Do not write scripts yet. Mark anything uncertain as "to confirm".

Prompt 3 -- closure note
---
the issue is now reolved . Fix  1. Fast Startup is suppressing the logon script was confirmed . we disabled fast start up and both S: and P: drives
mapped successfully. User confirmed working. No data loss.

Using the triage summary and fix steps already in this conversation
as context, write a closure note in this structure:
Resolved. Cause: {cause}. Action: {action taken}. Preventive: {preventive step}. User confirmed working.
Return only the closure note.