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

## Keep upstream skills updated

Use [vendir](https://carvel.dev/vendir/) to maintain copied upstream skills.
Do not build a separate downloader or update skills by copying over their directories.

- `vendir.yml` defines upstream repositories, tracked branches, imported subdirectories, and local paths to preserve.
- `vendir.lock.yml` records the exact imported commits. Generate it with vendir, never by hand.
- Leave Git fetch depth unset so locked restores can fetch older commits after upstream advances.
- Keep imported files and both vendir files in the same commit or PR.
- Only paths listed in `vendir.yml` are managed by vendir. Treat other skills as locally maintained until their provenance and adaptations are established.

The managed imports are:

| Local directory | Upstream | Imported directory |
| --- | --- | --- |
| `plugins/pstack` | `cursor/plugins` | `harness/pstack/claude-code` |
| `vendor/evals-skills` | `ai-evals-course/evals-skills` | Repository root |
| `vendor/scientific-agent-skills` | `K-Dense-AI/scientific-agent-skills` | Repository root |

All three imports track `main`. The initial lockfile records the snapshots already present, so setup does not upgrade them.
`vendor/evals-skills/SOURCE.md` records its original import. Use the lockfile for the current upstream revision.
The adapted engineering suite, OptMem, and other unlisted skills remain locally maintained.
`vendor/scientific-agent-skills` contains only upstream files. Keep its local additions under `local/scientific-agent-skills/`.

Local, hand-authored work lives in `plugins/<plugin>/skills/<skill>/` and is registered in
`.claude-plugin/marketplace.json`. Upstream imports live under `vendor/` and are never copied
into `plugins/`.

### Update imports

Run these commands from the repository root. Install vendir 0.46.3 or newer first.

1. Inspect `git status --short`, including untracked files under managed directories.
   Preserve existing work before syncing. Vendir replaces managed contents and does not merge local edits.
   If the working tree contains someone else's work, test the update in a separate temporary copy.
2. Run `vendir sync` to fetch the configured branches and regenerate the lockfile.
3. Review `git diff` and new files. Check deletions, skill instructions, bundled scripts, licenses, and plugin manifests.
4. Run `python3 scripts/verify-vendir.py` to compare all imported files with their locked versions in a temporary copy.
   This requires vendir and network access. It checks local exclusions and leaves the working tree unchanged.
   Run additional checks for any local customizations you change.
5. Commit the reviewed imported files, `vendir.yml`, and `vendir.lock.yml` together.

To reproduce the recorded commits without advancing upstream versions, run:

```sh
vendir sync -l
```

This command also replaces managed contents. Apply the same working-tree check first.
To preview an update, copy `vendir.yml`, `vendir.lock.yml`, and the managed directories to a temporary directory, then run vendir there.
Include the managed directories so the preview contains preserved local files.

### Preserve local customizations

- Keep new custom skills outside managed upstream directories.
- Use `ignorePaths` for regular local files inside an imported tree, or `manual: {}` for a separate local content directory.
  Preserved paths do not receive upstream updates. Review them separately when upstream changes affect their behavior.
- With vendir 0.46.3, ignore patterns must not match directories or symlinks.
  List local reference files explicitly. Register additional local files before the next sync.
  Keep virtual environments, caches, and linked skills outside directories managed by a Git source.
- Do not use `excludePaths` to protect local work. It filters incoming files and does not preserve existing files.
- For regular edits to upstream-owned files, maintain a fork or use Git subtree and merge upstream changes.
  Do not silently freeze an entire skill tree with broad ignore patterns.

Pstack preserves four files with local Claude skill paths and Codex symlink instructions.
Evals preserves `SOURCE.md` and the three local reference files listed in `vendir.yml`.
When updating these imports, compare the protected instruction files with upstream and reconcile them manually.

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

### Register another upstream

1. Confirm the source repository, branch, source subdirectory, license, and local adaptations.
2. Add a separate managed directory to `vendir.yml`. Never make the repository root or all of `plugins/` a managed directory.
3. Add its path to `IMPORTS` in `scripts/verify-vendir.py` so verification covers the new import.
4. Use `newRootPath` for a selected upstream subdirectory and preserve required license notices.
5. Declare local paths before the first sync. Preview in a temporary copy and compare it with the existing import.
6. Generate the lockfile with vendir and review the result before replacing the existing copy.

Keep updates manual initially. If scheduling is added later, have it open update PRs for review rather than merging automatically.
