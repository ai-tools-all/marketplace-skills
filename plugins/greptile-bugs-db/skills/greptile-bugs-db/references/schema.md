# `bugs-greptile` schema

Use `qdb schema bugs-greptile` as the source of truth before changing data.

`pull_requests` identifies a reviewed pull request by `repository` and
`number`. It stores its URL, title, head/base refs and SHA, review source, and
review timestamp.

`findings` stores one review finding per `external_comment_id` and joins to a
pull request through `pull_request_id`. Its important fields are:

- review context: `reviewer`, `severity`, `category`, `summary`, `body`,
  `file_path`, `start_line`, `line`, `reviewed_commit`, `comment_url`, and
  `commented_at`;
- assessment: `usefulness` (`useful`, `partially_useful`, `not_useful`, or
  `unassessed`) plus `usefulness_rationale`;
- outcome: `disposition` (`implemented`, `partially_implemented`, `no_action`,
  `deferred`, or `invalid`), `decision_summary`, `implementation_details`, and
  `implementation_commit`;
- evidence: `validation_status` (`not_run`, `running`, `passed`, `failed`, or
  `partial`) and `validation_evidence`.

`metadata_json` holds compact, non-queryable source metadata such as the
Greptile review ID, action SHA, or suggested command. Keep queryable facts in
normal columns.
