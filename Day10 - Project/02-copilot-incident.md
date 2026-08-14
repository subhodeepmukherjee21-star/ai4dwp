# Copilot Incident — Expanded Analysis
Date: 2026-08-14

Summary
- A paralegal reported that Copilot returned a client matter she claims she has never had access to. This is a data-access/permissions security signal, not merely "AI weirdness."

Why this is a security signal
- Copilot surfaces content through connectors (Graph, SharePoint, document-management connectors) and generally only returns material the calling identity can access. If a user sees a matter they should not, one of the following is likely true:
  - Over-provisioned permissions: the user's group memberships or ACLs grant broader access than expected after the Win11/Intune migration.
  - Connector/indexing overshare: SharePoint/Graph indexing or connector configuration exposed documents to the search/indexing layer despite item ACLs.
  - Migration mapping errors: migration or Intune device registration changed effective credentials or tenant-scoped tokens, creating temporary privilege expansion.
  - Cached or delegated tokens/service principals: a service account or connector may have excessive privileges allowing Copilot to surface content across boundaries.

Why NOT to treat this as "AI hallucination"
- A hallucination is generated content with no underlying source. Here the user saw an actual client matter; therefore the control plane (permissions/indexing/connector) allowed its retrieval. Treat as an access-control failure until proven otherwise.

What you MUST NOT do
- Do NOT ask the user to recreate the Copilot query (risking further exposure).
- Do NOT delete, modify, or overwrite Copilot/M365/Graph audit logs or the document app package before preservation.
- Do NOT patch/rollback live systems before preserving evidence and informing IR/legal.
- Do NOT close the report as "AI weirdness" or reclassify it as low priority.
- Do NOT publicly name the client or matter in unencrypted channels.

Two-sentence escalation to Security (send immediately)
"Potential data-exposure: Copilot returned a client matter to a user without recorded ACL membership. Preserve Copilot/M365/Graph audit logs and connector/indexing state now; request IR/security to assess scope and next steps for legal notification." 
