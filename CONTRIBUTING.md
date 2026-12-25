# Contributing

Thanks for your interest. This repo is a community-friendly collection of DevOps skills for AI coding tools. Issues and PRs are welcome.

**Contents:** [Repository structure](#repository-structure) · [Add or improve a skill](#add-or-improve-a-skill) · [Skill file format](#skill-file-format) · [Add a rule ID](#add-a-rule-id) · [Eval cases](#eval-cases) · [Testing](#testing) · [Add a plugin](#add-a-plugin) · [Add an MCP server](#add-an-mcp-server) · [Promote a backlog spec](#promote-a-backlog-spec) · [Open a pull request](#open-a-pull-request)

## Setup

```bash
pip install pre-commit && pre-commit install
```

That runs the six free gates on every commit, in about six seconds, with no credential
of any kind. It is the same `validate.sh` CI runs.

The behavioral evals are deliberately **not** a commit hook. They take 45 to 90 minutes
and 2.5% of their prompts are non-deterministic, so as a hook they would waste an hour
per commit and block commits at random. They are run manually instead.

One-time dependency for the generator and checks:

```bash
pip3 install --break-system-packages pyyaml   # macOS Homebrew Python
pip install pyyaml                            # other environments
```

## Repository Structure

```
devops-skills/
  .claude-plugin/            ← plugin.json (devops-skills) + marketplace.json (repo = its own marketplace)
  skills/                    ← Canonical skill sources, one dir per skill (edit here)
    <name>/SKILL.md          ← the skill body (tf, k8s, ci, owasp, docker, finops, deploy, adr, wrapper-tf, …)
    <name>/evals/            ← static eval fixtures + validate.sh (file-input skills)
    <name>/references/*.md   ← depth-on-demand docs the skill loads when needed
                               (docker, finops, gitops, incident, observability, tf-plan;
                                owasp keeps its three at the skill root)
    specs/                   ← Backlog spec docs (not active skills)
  rules/rule-ids.yaml        ← Canonical shared rule-ID registry (single source of truth)
  .cursor/rules/             ← Generated Cursor rules (.mdc), from scripts/generate.sh
  AGENTS.md                  ← Generated Codex skill doc, from scripts/generate.sh
  agents/                    ← Reserved for Claude Code agents
  hooks/                     ← Shipped with the plugin (registered via hooks.json)
    hooks.json               ← Plugin hook config (uses ${CLAUDE_PLUGIN_ROOT})
    session-banner.sh        ← SessionStart: prints repo/branch/AWS/kube context
    bash-guard.sh            ← PreToolUse(Bash): blocks destructive patterns
  templates/
    CLAUDE.md                ← Copy into project repos for always-on team context
    settings.json            ← Global ~/.claude/settings.json defaults (perm allow/deny)
  scripts/
    bootstrap.sh             ← One-liner installer
    install.sh               ← Flag dispatcher (--claude / --cursor / --codex / --all)
    install-claude.sh        ← Claude adapter: skills, plugins, MCP
    install-cursor.sh        ← Cursor adapter: links .cursor/rules
    install-codex.sh         ← Codex adapter: links AGENTS.md
    generate.sh              ← Build Cursor + Codex adapters from skills/<name>/SKILL.md
    mcp.sh                   ← Interactive MCP server install (Claude only)
    set-aws-profile.sh       ← Switch AWS profile for AWS MCP servers
  config/
    plugins.txt              ← Claude plugins to install
    marketplaces.txt         ← Claude plugin marketplaces
  _docs/
    CHEATSHEET.md            ← Example prompts per skill and MCP server
    REVIEW-REPORT.md         ← Persisted review-report format + path convention
  _test/                     ← Dockerfile + test.sh for the install harness
  CHANGELOG.md  CONTRIBUTING.md  SECURITY.md  LICENSE  README.md
```

---

## Add or improve a skill

Start from `templates/skill/` (rename `SKILL.md.template` to `SKILL.md`), which carries the frontmatter, the standard
sections, and a delete-me checklist. Copying beats writing from empty.

1. Skills live in `skills/<name>/SKILL.md` (single canonical source; one directory per skill, with `evals/` and references co-located). They ship as the `devops-skills` plugin.
2. Frontmatter must include `name`, `description`, `metadata`, and `paths` (when the skill should auto-trigger on file globs).
3. Body follows the [skill file format](#skill-file-format) below: a short purpose paragraph, a Keywords section, an Output Artifacts table, then one section per mode (REVIEW / NEW / …).
4. Register any new rule IDs in `rules/rule-ids.yaml` **before** using them in the skill's Rule Catalog. See [Add a rule ID](#add-a-rule-id).
5. Add [fixture cases](#fixture-cases) under `skills/<name>/evals/cases/` and
   [trigger-phrase evals](#trigger-phrase-evals) in `skills/<name>/evals/prompts.md`.
6. Iterate on the skill and run `bash scripts/check-evals.sh`.
7. Run `bash scripts/generate.sh`, which rebuilds `.cursor/rules/<name>.mdc` and `AGENTS.md` from your source.
8. Commit `skills/<name>/SKILL.md`, any registry change, the new `.cursor/rules/<name>.mdc`, and the updated `AGENTS.md`.
9. Add the skill to the right category table in `README.md`, and to the relationship diagram if it consumes or is consumed by another skill.
10. Add a `CHANGELOG.md` entry under `## [Unreleased]`.
11. If you bump the plugin version, bump it in **both** `.claude-plugin/plugin.json`
    and `.claude-plugin/marketplace.json`, and add the matching `## [X.Y.Z]`
    changelog section. `check-versions.sh` fails if the three disagree.

### Skill file format

```markdown
---
name: skill-name
description: "Concise description: include when to use and key trigger keywords"
safety: read-only         # read-only | runs-commands | writes-files
metadata:
  version: 1.0.0
  author: Your Name
  category: devops
  updated: YYYY-MM-DD
paths:                    # optional: auto-trigger on these globs
  - "**/*.tf"
allowed-tools:            # optional: review skills use Glob + Read only (no writes)
  - Glob
  - Read
---

# Skill Title

One-line summary.

## Keywords
keyword1, keyword2, keyword3

## Output Artifacts

| Request | Output |
|---------|--------|
| "do X" | Produces Y |

---

## SECTION — ...
```

Review skills produce the standard output shape:

```
BLOCKING — Must fix before [MR/deploy/merge]
[file:line] RULE-ID Issue → recommendation

ADVISORY — Should fix
[file:line] RULE-ID Issue → recommendation

Summary: X blocking issue(s), Y advisory issue(s).
```

Three severity models exist (catalog-fixed, judged-per-finding, and dollar-impact). Pick the one that matches your skill and say which in the skill body; see the table in `README.md`.

### Reference docs

Keep `SKILL.md` under 500 lines and push depth into `skills/<name>/references/*.md`,
loaded by the skill only when a task needs it. The body carries the rules and the review
flow; a reference carries the material a reader would otherwise have to look up
elsewhere (PromQL patterns, force-replacement attribute tables, failure-mode diagnosis).

Link them inline where they are relevant, and list them once near the end of the body so
the set is discoverable. Do not pre-load them from the body; the point is that they cost
nothing until needed.

### Persisted review reports

Review skills stay `read-only`. When a review should be saved to a file, the skill
produces the content in the format at [`_docs/REVIEW-REPORT.md`](_docs/REVIEW-REPORT.md)
and names the path; the session performs the write. Do not add `Write` to a review skill
to let it save its own output, because that flips it to `writes-files` and the read-only
guarantee is worth more than the convenience.

### The `safety` label

Every skill declares its blast radius in frontmatter. `check-skills.sh` asserts the label matches what `allowed-tools` actually permits, so it cannot drift into a comfortable lie:

| Label | Means | `allowed-tools` must be |
|---|---|---|
| `read-only` | Cannot mutate anything. Reads files, reports findings. | `Glob` / `Read` / `Grep` only |
| `runs-commands` | Shells out to external tooling (`npm audit`, `gh api`, `aws`), writes no files. | includes `Bash`, no `Write`/`Edit` |
| `writes-files` | Creates or edits files in the user's repo. | includes `Write` or `Edit`, or is omitted entirely |

Omitting `allowed-tools` grants every tool, so the only honest label for that case is `writes-files`. Default to `read-only` and widen only when the skill genuinely needs more: a review skill that prints a scaffold in its reply is still `read-only`.

## Add a rule ID

`rules/rule-ids.yaml` is the canonical vocabulary for every finding ID a skill can emit, shared with the [auditkit](https://github.com/clouddrove-ci/auditkit) audit engine.

1. Format is `DOMAIN-CATEGORY-NNN` (e.g. `TF-STATE-001`, `SEC-IAM-003`, `COST-NET-001`).
2. Add the ID to `rules/rule-ids.yaml` under the matching domain, with its severity and a one-line meaning.
3. Only then reference it in a skill's Rule Catalog. `scripts/check-rule-ids.sh` (and CI) reject unknown IDs.
4. Framework and compliance IDs (`SOC2-*`, `CIS-*`, `NIST-*`, …) are exempt and pass without a registry entry.

An ID's meaning is a public contract. Do not repurpose an existing ID for a different check; add a new one and note any removal in `CHANGELOG.md`.

### Every registry ID must be emitted or declared

`check-rule-ids.sh` enforces both directions. A skill cannot emit an ID that is
not in the registry, **and** a registry ID that no skill emits must be declared
under `_unemitted`:

```yaml
_unemitted:
  reserved:          # not implementable from files, with the reason
    SEC-DNS-001: 'DNSSEC state is a live zone property, not a file'
  planned:           # implementable, names the skill that should own it
    SEC-PUB-001: 'tf, wrapper-tf — public bucket ACL or policy in source'
```

This used to be a silent `note:` that nobody read, which let dead vocabulary
accumulate. A registry entry with no skill behind it reads as coverage and is
not, so the declaration forces the decision to be visible. The `planned` bucket
doubles as the worklist: implementing one means adding the rule to that skill's
catalog with fixtures, then deleting its line here. The check fails if an ID is
both emitted and declared, or if a declaration names an ID that no longer
exists.

## Eval cases

Review skills ship a `skills/<name>/evals/` folder that proves correctness without running a model:

```
evals/
  cases/
    <case-name>/
      <fixture file>    ← input (e.g. .tf, Dockerfile)
      expected.txt      ← one rule ID per line the skill MUST report; empty = clean pass
  validate.sh           ← copy verbatim from any existing skill (e.g. skills/terraform/evals/validate.sh)
```

`validate.sh` asserts every ID in `expected.txt` exists in the skill's Rule Catalog, and that `clean-*` cases have an empty `expected.txt`. Run it with `bash skills/<name>/evals/validate.sh`.

### Trigger-phrase evals

Fixture evals prove a skill's *rules* fire correctly. They say nothing about
whether the skill gets **loaded**, and the `description` is the only text the
model reads when deciding. A perfect rule catalog behind a weak description never
runs, and no other check in this repo notices.

So every skill also ships `evals/prompts.md`:

```markdown
## Should load
- "review my terraform before I raise the MR"
- "check my .tf files"

## Should not load
- "is this plan safe to apply?" → `terraform-plan-review`, the plan is a different artifact
- "review my infra" → ask which artifact, load nothing
```

Four positive prompts minimum, in words someone would actually type rather than
slash commands. Skills whose scope overlaps another's must carry at least one
negative prompt, and every negative prompt names where it should go instead, so a
failure tells you which skill over-triggered rather than only that one did.
`check-prompts.sh` enforces all of that; `run-behavioral-evals.sh --triggers`
runs them for real.

Copy `templates/skill/evals/prompts.md` to start.

### Fixture cases

Include at least one `clean-*` case (a fixture that must produce zero findings) alongside the violation cases; that is what catches false positives.

**Secret-shaped values in fixtures must not match a real scanner pattern.** A fixture
proving a skill detects a committed credential needs something that reads as a
credential, but GitHub push protection scans this repo and blocks the push on a literal
matching a known provider format (`sk_live_…`, `ghp_…`, `AKIA…`, and so on). Use an
obviously inert value under a revealing key name:

```yaml
STRIPE_SECRET_KEY: sk_live_REDACTED_FIXTURE_VALUE_NOT_A_REAL_KEY
```

The key name carries the signal the skill needs; the value carries none a scanner will
match. Do not resolve a blocked push by clicking the bypass URL. The block is the same
control this repo's own `app-security-scan` and `kubernetes` skills exist to enforce, and a repo that
bypasses it teaches everyone reading the history that bypassing is normal.

## Testing

Run the same checks CI runs, before you push:

```bash
bash scripts/validate.sh
```

That runs all six free checks in CI's order. Individually:

```bash
bash scripts/check-skills.sh             # frontmatter: name, description, safety
bash scripts/check-versions.sh           # plugin.json / marketplace.json / CHANGELOG agree
bash scripts/check-rule-ids.sh           # every rule ID exists in the registry
bash scripts/check-evals.sh              # fixture evals match the Rule Catalog
bash scripts/check-prompts.sh            # trigger-phrase evals pin the boundaries
bash scripts/generate.sh --check         # .cursor/rules/ + AGENTS.md up to date
```

FAIL blocks. WARN is advice. Do not work around a failing check: fix the
content, or change the check in its own pull request.

CI runs on every push to `main` and every pull request (`.github/workflows/test.yml`), with six gates:

1. Docker install harness
2. Adapter sync (`.cursor/rules/`, `AGENTS.md` regenerated from `skills/<name>/SKILL.md`)
3. Skill frontmatter lint
4. Version consistency (`plugin.json`, `marketplace.json`, `CHANGELOG.md`)
5. Rule-ID registry check
6. Fixture evals (Tier-1)
7. Trigger-phrase evals
8. ShellCheck on `scripts/`

The install harness locally (requires Docker):

```bash
bash _test/test.sh
```

It builds `_test/Dockerfile`, which runs `install.sh` in a clean container with a stubbed `claude` CLI and `CI=true` to skip interactive MCP prompts. It verifies all skills install and all plugins resolve without error.

### Behavioral evals (Tier-2, opt-in)

The `eval fixtures` gate above (Tier-1) only checks that eval docs are internally consistent: rule IDs in `expected.txt` exist in the catalog, and `clean-*` cases expect nothing. It never runs a skill against its fixture, so a skill could regress silently (stop detecting a real violation) and Tier-1 would still pass.

`scripts/run-behavioral-evals.sh` is the Tier-2 gate: it invokes each skill via `claude -p` against its fixtures and diffs the live findings against `expected.txt`. It is opt-in because it spends API tokens, so it is not wired into the free six-gate CI. Run it manually or on a nightly schedule:

```bash
EVALS=1 bash scripts/run-behavioral-evals.sh              # every skill with evals/
EVALS=1 bash scripts/run-behavioral-evals.sh tf k8s       # just these skills
EVALS=1 bash scripts/run-behavioral-evals.sh --triggers   # descriptions, not rules
EVALS=1 bash scripts/run-behavioral-evals.sh --repeat 3 tf # pass@3
```

There is no schedule: Tier-2 is run manually, triggers-first. Run `--triggers` after
changing any skill `description`, the fixtures for a skill whose detection logic
changed, and both after adding a rule. Locally you need no credential, since your
`claude` CLI is already logged in.

`.github/workflows/behavioral-evals.yml` is `workflow_dispatch` only, for when a run
should be recorded against a commit. See
[`_docs/EVAL-RESULTS.md`](_docs/EVAL-RESULTS.md) for why it is not scheduled, and the
cost that choice accepts.
Use `--repeat` when investigating a failure: a case that fails in some passes and not
others is a flake, one that fails every pass is a regression.

Run Tier-2 for any skill whose detection logic you changed, and record the run in
[`_docs/EVAL-RESULTS.md`](_docs/EVAL-RESULTS.md). The harness refuses to run if the
installed plugin version does not match `plugin.json`, because a green run against
a stale install reports the repo as verified while testing code that is not in it.

When a case fails, the eval is at least as likely to be wrong as the skill. The
first real run produced three failures and all three were bad expectations.

## Add a plugin

Add a line to `config/plugins.txt`:

- `name@marketplace`: for official Claude plugin marketplace installs
- `hub:github-org/repo`: for plugins installed via `npx claudepluginhub`

If it comes from a new marketplace, also add that to `config/marketplaces.txt`. Add a row to the Plugins table in `README.md`, then commit. Teammates pick it up on their next `./scripts/install.sh`.

## Add an MCP server

1. Add an interactive block to `scripts/mcp.sh` following the existing pattern (check if installed → prompt via `_ask` → register). `mcp.sh` is *sourced* by `install.sh`, so it must not use exit semantics that kill the parent shell.
   - **Local/stdio** servers: `claude mcp add-json <name> '{"command":...,"args":...}' -s user`
   - **Remote/HTTP** servers (e.g. `outline`): `claude mcp add <name> <url> --transport http -s user` (auth via browser OAuth on first use)
2. If the server uses AWS credentials, add it to the `AWS_MCP_SERVERS` list in `scripts/set-aws-profile.sh`.
3. Add a row to the MCP Servers table in `README.md` and an example prompt to `_docs/CHEATSHEET.md`.
4. Commit and push. Teammates pick it up on their next `./scripts/install.sh`.

## Promote a backlog spec

`_docs/specs/` contains spec drafts that have not been authored as runnable skills yet. To promote one:

1. Pick a spec (e.g. `_docs/specs/aws-cost.md`).
2. Create `skills/aws-cost/SKILL.md` with proper frontmatter.
3. Distill the spec into actionable instructions following the [skill file format](#skill-file-format).
4. Register its rule IDs, add eval cases, run `scripts/generate.sh`.
5. Delete the spec file once superseded.

## Open a pull request

- One skill (or one focused fix) per PR. Do not bundle unrelated edits.
- Branch naming: `feat/<name>`, `fix/<name>`, `chore/<name>`, `docs/<name>`. Never push to `main`.
- Commit subject: imperative, ≤72 chars, then a blank line and a body explaining the *why*.
- Include a brief example of the output the skill should produce.
- The `test` workflow fails if generated adapters are out of sync. Fix locally with `scripts/generate.sh`.

## Writing style

- No em dashes or literal double hyphens in prose you write (docs, skill body text, commit messages, PR bodies). Use commas, colons, periods, or parentheses. The one exception is the fixed output convention every skill already shares (`BLOCKING — Must fix …`, `## REVIEW — …`); leave those alone so findings stay parseable across skills.
- No filler words (delve, leverage, robust, seamless, utilize, elevate, unlock, …). Plain direct words.
- Check the latest stable version on GitHub releases or the official registry before pinning any dependency, tool, action, or base image. Do not guess from memory.

## Code of conduct

Be kind. Critique ideas, not people. No spam, no off-topic, no sales.

## License

By contributing you agree your work is licensed under the MIT License (see `LICENSE`).
