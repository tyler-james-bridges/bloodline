---
updated: 2026-12-25
status: active
owner: bloodline
tags: [audit]
---
# Pulse Check

Review the last seven days of accessible commits, PRs, chats, and notes.
State the date range and access gaps. Compare evidence with the index and
relevant records. Investigate stale records before changing them.

Group up to ten prioritized decisions under ADD, EDIT, and DELETE. Include
the path, evidence, exact proposed change, and one recommended choice per item:
approve, revise, or skip. Exclude secrets and private transcripts.

Stop for approval. Apply only selected changes on `audit/YYYY-MM-DD`, refresh
dates and the index, and summarize the review in `audits/YYYY-MM-DD.md`.
Commit on the branch, run `bloodline check`, and open a PR after it passes.
