# Incident Triage 5: Contract Specialist – Copilot gives generic answers on contract templates

## Summary
Contract specialist reports that Copilot gives vague, generic answers when asked about clauses in the contract templates library and does not appear to read the underlying documents.

## Likely cause (ranked)
1. data indexing lag
2. permissions/access boundary
3. license/client prerequisite issue
4. sensitivity label restriction
5. genuine Copilot fault

## Fastest check
Check whether the contract templates library is accessible to the user, indexed correctly, and whether the documents are in approved locations that Copilot can read and search.

## Is this actually a Copilot bug?
Unclear.

Justification: Generic answers often happen when Copilot is not seeing the expected internal documents, either because they are not indexed, not accessible, or not discoverable from the user’s environment. This is more likely than a true engine fault, but it is not certain until the library access and indexing are reviewed.

## Suggested response
- Confirm the user can open the contract templates library in SharePoint or OneDrive.
- Verify the library is indexed and that the documents are in approved locations for Copilot.
- Check if the files have access restrictions or a label that could alter what Copilot can read.
- If the documents are accessible but Copilot still answers generically, test with a known file and compare output.

## Immediate support action
- Review access and permissions to the templates library.
- Confirm that the correct library is the source for the question.
- Test whether Copilot can summarise a known document from that library.
- If the library is accessible and indexed but still generic, escalate for deeper service review.

---

## End-user communication for this ticket

Hi,

Thanks for reporting this. The most common reason for vague Copilot answers is that it is not actually seeing the documents you expect it to use, or the documents are not yet fully available to it.

This can happen if the files are not accessible to your account, if they have not been indexed yet, or if the library is not the right place for the question you are asking.

What to do next:
1. Please open one of the contract templates in SharePoint or Word to confirm you can access it normally.
2. Try a very direct question using a known template and ask Copilot to summarise the content, rather than asking a broad question about the whole library.
3. If the file is available but Copilot still gives generic answers, let us know which template you used and what you asked.
4. If the documents are protected or restricted, tell us which ones they are so we can check the access model.

This is usually a document access or indexing issue rather than a problem with the wording itself. We will check the library and the access path to confirm what Copilot can actually read.

Thank you for your patience while we investigate.
