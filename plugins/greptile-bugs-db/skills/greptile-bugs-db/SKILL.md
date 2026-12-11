---
name: greptile-bugs-db
description: Record, update, and query Greptile pull-request findings in the qdb-managed bugs-greptile SQLite database. Use when a user wants Greptile review comments preserved with usefulness, disposition, implementation, or validation context; do not use for generic issue tracking or for replying to GitHub reviews.
---

# Greptile bugs database

Use `qdb` to manage and query the registered `bugs-greptile` SQLite database.
The database file is managed by qdb; do not bypass it with a direct `sqlite3`
invocation or edit its file directly.

## Record a review finding

1. Verify `bugs-greptile` is registered with `qdb list`. If it is absent, say
   so; create or register a database only when the user asks for that action.
2. Read the requested PR's review comments and preserve their exact GitHub
   comment ID, URL, reviewer, timestamp, reviewed commit, priority, file, and
   line context. Do not infer facts that the review does not provide.
3. Read [the schema reference](references/schema.md). Upsert the PR context,
   then insert the finding through `qdb query bugs-greptile`. Check the unique
   `external_comment_id` first so a rerun does not duplicate the finding.
4. Unless the user has assessed the comment, record `usefulness = 'unassessed'`
   with a rationale that it awaits assessment. Use `disposition = 'deferred'`
   and `validation_status = 'not_run'` until a concrete decision or validation
   exists. Never invent an implementation commit, test result, or usefulness
   judgment.
5. For a resolved finding, capture both the decision and evidence: the chosen
   disposition, the relevant implementation commit if one exists, and the
   exact validation command/result. Preserve why a suggestion was adapted or
   rejected when its literal recommendation was not viable.
6. Query the inserted or updated row and report a short summary of the saved
   IDs, assessment, disposition, and validation state.

## Updates and safety

- Treat `usefulness`, its rationale, and the disposition as maintainer-owned
  assessments. Do not overwrite them during a refresh unless the user asks.
- Update mutable PR metadata (for example, a new head SHA) separately from a
  finding's historical reviewed commit.
- This skill records context only. Do not reply to, resolve, dismiss, or
  otherwise modify a GitHub review unless the user explicitly requests it.
