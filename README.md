# marketplace-skills

Agent skills — one registry, one install model, searchable by the agent at runtime.

- **Local, hand-authored skills** live in `plugins/<plugin>/skills/<skill>/` and are registered in
  [`.claude-plugin/marketplace.json`](.claude-plugin/marketplace.json).
- **Upstream snapshots** live in `vendor/` (and `plugins/pstack`, which is a vendored plugin) as plain
  committed files with no syncing tool: refresh deliberately, review the diff, commit.
- **Runtime discovery** is [skulto](https://github.com/adamos486/skulto): it indexes this repo,
  answers `skulto_search` over MCP, and hands the agent the skill text. Skills do not need to be
  installed into a harness to be used.

## Layout

```
.claude-plugin/marketplace.json   the registry: one entry per plugin
plugins/<plugin>/
  .claude-plugin/plugin.json      name, description, "skills": "./skills/"
  skills/<skill>/SKILL.md         a skill, plus optional references/, scripts/, assets/
  commands/                       optional slash commands (for command-only plugins)
vendor/<name>/                    frozen upstream snapshots, never copied into plugins/
tools/                            non-skill tooling (skill-utils)
scripts/link-skills.sh            generate ~/.agents/skills symlinks from the registry
local/                            gitignored runtime state, venvs, caches
```

Invariants:

1. A skill exists only as `plugins/<p>/skills/<s>/SKILL.md` or inside a `vendor/` snapshot.
2. Upstream is registered by path, never duplicated into `plugins/`.
3. Skill names are unique across the whole repo — harnesses flatten skills into one namespace.
   `scripts/link-skills.sh --check` enforces it.

## Plugins

| plugin | skills | notes |
| --- | --- | --- |
| `feynman` | 17 | research workflows; each skill routes to a prompt template in `prompts/` |
| `pstack` | 60 | poteto's engineering stack, vendored from `cursor/plugins` v0.15.51 |
| `doc` | 1 | structured documentation, experiments, checkpoints |
| `optmem` | 1 | append-only agent memory |
| `add-a-loop` | 1 | recurring reminders via the qdb loops subsystem |
| `deep-research` | 1 | MECE-decomposed parallel research with cited output |
| `greptile-bugs-db` | 1 | query Greptile PR findings in the qdb SQLite database |
| `ast-grep` | 1 | structural search and rewriting |
| `pdf` | 1 | two-up imposition via a bundled script |
| `writing-technical` | 1 | bottom-line-first technical writing style |
| `visualisations` | 1 | Tufte-derived analytical design and sparklines |
| `advise` | 0 | command only — consult the registry before starting work |
| `bug-detective` | 0 | command only — step-by-step debugging |
| `retrospective` | 0 | command only — capture session learnings as a skill |

## Use

**As a Claude Code marketplace**

```
/plugin marketplace add ai-tools-all/marketplace-skills
/plugin
```

**As a skulto registry (search + on-demand read, no install)**

```sh
skulto add ai-tools-all/marketplace-skills
skulto pull                      # index every SKILL.md in the repo
```

The agent then calls `skulto_search "<task keywords>"` over MCP, picks a slug, and reads
`skulto://skill/<slug>`. One meta skill (`find-skill`) is the only skill a project needs installed.

**As plain symlinks**

```sh
scripts/link-skills.sh --dry-run   # preview
scripts/link-skills.sh            # link every skill into ~/.agents/skills
```

The script only touches symlinks that point into this repo; entries owned by dotfiles or another
checkout are reported and left alone.

## Add a skill

```sh
mkdir -p plugins/<plugin>/skills/<skill>
$EDITOR plugins/<plugin>/skills/<skill>/SKILL.md     # need name + a description with trigger conditions
scripts/link-skills.sh --check                       # no duplicate names
```

Register a new plugin by adding `plugins/<plugin>` to `.claude-plugin/marketplace.json`.

## Provenance

| path | upstream | version |
| --- | --- | --- |
| `plugins/pstack` | `cursor/plugins` (`harness/pstack/claude-code`) | 0.15.51 |
| `vendor/scientific-agent-skills` | `K-Dense-AI/scientific-agent-skills` | 2.72.0 |
| `vendor/evals-skills` | `ai-evals-course/evals-skills` | 0.3.1 |

Every plugin here originates from an upstream that ships its own license; those licenses stay in
their trees. Everything else in this repo is MIT — see [LICENSE](LICENSE).
