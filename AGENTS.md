# Skills Registry

## Commands

### /advise
Search the skills registry for relevant insights before starting new work.
1. Read the user's goal
2. Search plugins/ for related skills by scanning description fields
3. Summarize relevant findings: what worked, what failed, recommended parameters

### /retrospective  
Save learnings from the current session as a new skill.
1. Summarize key findings from the conversation
2. Create a new plugin folder using templates/experiment-skill-template/
3. Fill in SKILL.md with: goal, what worked, what failed, final parameters
4. Create a branch and open a PR to main

## Skill Template
Use ~/bin/skill-utils init to init the new template

## Rules
- Every skill needs a specific description field with trigger conditions

## Upstream snapshots

The trees under `vendor/` and `plugins/pstack` are **frozen snapshots** of upstream
repositories, committed as plain files. They are not synced by a tool: no lockfile, no
scheduled update. Refresh one deliberately, review the diff, and commit it as its own change.

| Local directory | Upstream | Snapshot of |
| --- | --- | --- |
| `plugins/pstack` | `cursor/plugins` → `harness/pstack/claude-code` | v0.15.51 |
| `vendor/evals-skills` | `ai-evals-course/evals-skills` | v0.3.1 (see `vendor/evals-skills/SOURCE.md`) |
| `vendor/scientific-agent-skills` | `K-Dense-AI/scientific-agent-skills` | v2.72.0 |

All three are MIT-or-equivalent licensed upstream; keep their `LICENSE` and attribution files intact.

- Local, hand-authored work lives in `plugins/<plugin>/skills/<skill>/` and is registered in
  `.claude-plugin/marketplace.json`. Never copy an upstream tree into `plugins/`.
- Upstream-owned files inside `plugins/pstack` that carry local adaptations:
  `docs/guide/01-setup.md`, `docs/guide/06-verify-and-ship.md`,
  `skills/create-verification-skill/SKILL.md`, `skills/maintain-verification-skill/SKILL.md`.
  Reconcile these by hand when refreshing pstack.
- Keep virtual environments, caches, and runtime state outside imported trees (`local/` is gitignored).

To refresh a snapshot, replace the directory wholesale from the upstream tarball or clone,
diff it against the committed copy, and commit both the content and a one-line note of the
upstream version it came from. Never merge local edits into an upstream refresh implicitly.

### Register another upstream

1. Confirm the source repository, license, and any local adaptations.
2. Commit it under `vendor/<name>/` (or `plugins/<name>/` only when it is vendored as a plugin
   you publish, like pstack) with its license files.
3. Record it in the table above with the version snapshot.
### Use the scientific environment and local doc skill

Local additions live outside `vendor/scientific-agent-skills/`:

- `local/scientific-agent-skills/.venv/` contains the Python environment.
- `local/scientific-agent-skills/skills/doc` links to `plugins/doc/skills/doc`.
- `local/scientific-agent-skills/tests/doc/` contains the local doc regression test.
- `local/scientific-agent-skills/.cache/`, `.state/`, `uv.lock`, and `codedb.snapshot` hold local runtime data and migration backups. Git ignores them.

Run the local doc test from the repository root:

```sh
local/scientific-agent-skills/.venv/bin/python -B local/scientific-agent-skills/tests/doc/test_scripts.py
```

Run the scientific repository's structural checks without writing caches into the import:

```sh
PYTHONDONTWRITEBYTECODE=1 local/scientific-agent-skills/.venv/bin/python -B -m pytest -p no:cacheprovider vendor/scientific-agent-skills/tests/_meta -q
```

Install packages into the external environment with `uv pip install --python local/scientific-agent-skills/.venv/bin/python <package>`.
Do not create virtual environments, caches, or a local doc registration inside the imported scientific tree.
The scientific test requirements are upstream-owned. Run local doc tests separately.
Upstream development instructions assume a standalone checkout. Use the external environment here so development commands do not recreate local state inside the import.
