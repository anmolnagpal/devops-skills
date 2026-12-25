# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Git workflow (MUST follow)

These rules apply to every push originating from this repo. They override default agent behavior.

1. **Never push directly to `main`.** Always create a branch (`feat/<name>`, `fix/<name>`, `chore/<name>`) and open a pull request.
2. **No `Co-Authored-By` trailers.** No "🤖 Generated with Claude Code" footers. No AI attribution of any kind in commit messages or PR bodies. Commits read as authored solely by the user.
3. **Use the repo's `git config user.name` / `user.email`.** Do not set or override identity per-commit. If unset, ask the user before configuring.
4. **One logical change per branch / PR.** Don't bundle unrelated edits.
5. **Commit message format** — imperative subject (≤72 chars), blank line, body explaining the *why*. Example:
   ```
   Pin Bun install to the oven-sh tap

   Bare `brew install bun` resolves to wrong formula on some Homebrew
   versions. Use the official tap explicitly so installs are deterministic.
   ```
6. **Confirm before pushing.** If the agent (Claude / Cursor / Codex) is about to push, list the commit summary + diff stat and ask "OK to push?" first.
7. **Never `--force` push to a shared branch.** Force-push only to your own short-lived feature branches, and only after confirming with the user.
8. **PR before merge.** Even for your own commits — open a PR, let CI run, then merge.

## Writing style
- Never use em dash (—) or literal double-hyphen (--) in output, code comments, commit messages, docs, or skill content. Use commas, periods, or parentheses instead.
- Never use common AI filler words: delve, leverage, robust, seamless, utilize, foster, tapestry, testament, boasts, elevate, unlock, unleash, dive in, game-changer, in today's world, it's important to note. Use plain direct words instead.

## Dependency / tool versions
- Before adding or pinning any dependency, package, tool version, or base image (Python, Go, Rust, Bash tooling, npm, Docker images, GitHub Actions, Terraform providers/modules, etc), check GitHub releases/tags or the official registry for the latest stable version first, then use that version. Do not guess or use a remembered/training-data version.

## Purpose

This repo distributes reusable Claude Code **skills**, **plugins**, and **MCP servers** to the team. Skills are markdown files that encode DevOps best practices; they ship as the **`devops-skills` plugin** (this repo is also its own marketplace), installed via `claude plugin install devops-skills@devops-skills`, alongside the team plugins and MCP servers wired by the install scripts.

## Validation commands

Run these locally before pushing — they are the same checks CI runs:

```bash
pip3 install --break-system-packages pyyaml   # one-time dep; --break-system-packages required on macOS Homebrew Python

bash scripts/check-skills.sh             # lint: frontmatter, safety label, no unscoped Bash
bash scripts/check-agentskills.sh        # every skill conforms to the agentskills.io standard
bash scripts/check-rule-ids.sh           # every rule ID in skills/ exists in rules/rule-ids.yaml
bash scripts/check-evals.sh              # eval fixtures reference only known rule IDs
bash scripts/generate.sh --check         # .cursor/rules/ + AGENTS.md are up to date
```

CI also runs ShellCheck on `scripts/` and a full Docker-based install harness (`_test/test.sh`).

## Installing / Updating

```bash
# Fresh install or update — pick tool(s) via flags
/bin/bash -c "$(curl -fsSL .../bootstrap.sh)" -- --all       # claude + cursor + codex
/bin/bash -c "$(curl -fsSL .../bootstrap.sh)" -- --claude    # Claude only (legacy)

# Manual after clone
./scripts/install.sh --all
./scripts/install.sh --claude --no-mcp --no-plugins          # skills only
./scripts/install.sh --cursor --project ~/work/repo          # per-project Cursor

# Switch AWS profile for MCP servers (eks-mcp-server, billing-mcp-server)
./scripts/set-aws-profile.sh [profile-name]
```

`install.sh` is idempotent — already-installed plugins, MCP servers, and symlinks are reused.
Edit `skills/<name>/SKILL.md` → run `bash scripts/generate.sh` → commit `.cursor/rules/`, `AGENTS.md`, `index.json`, `FRAMEWORKS.md`.

## Repository Structure

```
.claude-plugin/  ← plugin.json (devops-skills plugin) + marketplace.json (this repo = its own marketplace)
.codex-plugin/   ← plugin.json for Codex (same name and version as .claude-plugin)
skills/          ← Canonical skill sources, one dir per skill (edit here)
  <name>/SKILL.md   ← the skill body
  <name>/evals/     ← static eval fixtures + validate.sh (review skills)
  owasp/*.md        ← reference docs loaded on-demand by the owasp skill
  docker/, finops/  ← references + scripts, co-located with the skill
  specs/         ← Backlog spec drafts (not active; no SKILL.md, not generated)
.cursor/rules/   ← Generated Cursor .mdc rules (do not hand-edit)
AGENTS.md        ← Generated Codex skill doc (do not hand-edit)
index.json       ← Generated machine-readable skill catalog (do not hand-edit)
FRAMEWORKS.md    ← Generated MITRE ATT&CK / NIST CSF 2.0 / D3FEND coverage doc (do not hand-edit)
agents/          ← Reserved for Claude agents (currently empty)
clawhub/         ← Source files for the ClawHub listings (separate from the plugin, not generated)
scripts/         ← bootstrap, install (dispatcher), install-{claude,cursor,codex}, generate, generate-index, mcp, set-aws-profile
config/          ← plugins.txt, marketplaces.txt (external team plugins, not devops-skills)
templates/       ← CLAUDE.md template to copy into project repos
_docs/           ← CHEATSHEET.md with example prompts
_test/           ← Dockerfile + test.sh for Docker-based install testing
```

Skills install as the **`devops-skills` plugin** served from this repo's own marketplace (`.claude-plugin/marketplace.json`). `install-claude.sh` runs `claude plugin marketplace add <repo>` + `claude plugin install devops-skills@devops-skills`, so skills are namespaced `/devops-skills:<skill>` natively — no per-skill symlinks.

## Skill Architecture

### File Format

Every skill is a markdown file with YAML frontmatter:

```yaml
---
name: skill-name          # Invocation: /skill-name
description: "..."        # When/why to trigger (shown to Claude for selection)
metadata:
  version: X.Y.Z
  author: Name
  category: devops
  updated: YYYY-MM-DD
frameworks:               # Optional: security/compliance mappings (surfaced in index.json + FRAMEWORKS.md)
  mitre_attack:           # real ATT&CK Enterprise technique IDs (T####[.###])
    - T1190
  nist_csf:               # NIST CSF 2.0 subcategory IDs (e.g. PR.PS-06, DE.CM-01)
    - PR.PS-06
  d3fend:                 # MITRE D3FEND technique names
    - Input Validation
paths:                    # Optional: auto-trigger on these file patterns
  - "**/*.tf"
allowed-tools:            # Optional: restrict available tools
  - Glob
  - Read
---
# Skill content...
```

### Three-Tier Loading

1. **Metadata** (name + description) — Always in context; used for skill selection
2. **Skill body** — Loaded when skill triggers; target <500 lines
3. **Reference files** (e.g., `skills/owasp/`) — Loaded on-demand by the skill itself

### Current Skills

| Skill (Claude slash) | Source | Auto-triggers on |
|-------|------|-----------------|
| `/devops-skills:terraform` | `skills/terraform/SKILL.md` | `**/*.tf`, `**/*.tfvars` |
| `/devops-skills:kubernetes` | `skills/kubernetes/SKILL.md` | `**/values*.yaml`, `**/Chart.yaml`, Helm templates |
| `/devops-skills:gitlab-ci` | `skills/gitlab-ci/SKILL.md` | `**/.gitlab-ci.yml` |
| `/devops-skills:github-actions` | `skills/github-actions/SKILL.md` | `**/.github/workflows/*.yml` |
| `/devops-skills:github-repo` | `skills/github-repo/SKILL.md` | `**/CODEOWNERS`, `**/.github/dependabot.yml` |
| `/devops-skills:owasp` | `skills/owasp/SKILL.md` | Manual only |
| `/devops-skills:app-security-scan` | `skills/app-security-scan/SKILL.md` | Manual only |
| `/devops-skills:docker` | `skills/docker/SKILL.md` | `**/Dockerfile`, `**/docker-compose*.yml` |
| `/devops-skills:finops` | `skills/finops/SKILL.md` | Manual only |
| `/devops-skills:deploy-readiness` | `skills/deploy-readiness/SKILL.md` | Manual only |
| `/devops-skills:adr` | `skills/adr/SKILL.md` | `**/docs/adr/*.md` |
| `/devops-skills:terraform-wrapper` | `skills/terraform-wrapper/SKILL.md` | `_modules/**/*.tf`, `environments/**/*.tf` |
| `/devops-skills:terraform-plan-review` | `skills/terraform-plan-review/SKILL.md` | `**/tfplan*.json`, `**/*.tfplan.json` |
| `/devops-skills:gitops` | `skills/gitops/SKILL.md` | `**/argocd/**/*.yaml`, `**/flux-system/**/*.yaml`, `**/*helmrelease*.yaml` |
| `/devops-skills:observability` | `skills/observability/SKILL.md` | `**/prometheus*.yaml`, `**/alertmanager*.yaml`, `**/servicemonitor*.yaml` |
| `/devops-skills:incident-response` | `skills/incident-response/SKILL.md` | `**/docs/runbooks/*.md`, `**/docs/incidents/*.md`, `**/RUNBOOK.md` |
| `/devops-skills:security-logging` | `skills/security-logging/SKILL.md` | `**/audit-policy*.yaml`, `**/kube-apiserver*.yaml` |

Backlog spec drafts (not active): `_docs/specs/` — aws-cost, aws-security, azure-cost, azure-security, gcp-cost, gcp-security, kubernetes-cost, kubernetes-security.

### Rule ID registry

`rules/rule-ids.yaml` is the canonical vocabulary for every finding ID a skill can emit. Format: `DOMAIN-CATEGORY-NNN`. **Any new rule ID used in a `skills/<name>/SKILL.md` Rule Catalog must be registered here first** — `check-rule-ids.sh` (and CI) will reject unknown IDs. Framework/compliance IDs (`SOC2-*`, `CIS-*`, `NIST-*`, etc.) are exempt and pass without a registry entry.

### Eval cases

Review skills can ship a `skills/<name>/evals/` folder to prove correctness without a model:

```
evals/
  cases/
    <case-name>/
      <fixture file>    ← input (e.g. .tf, Dockerfile)
      expected.txt      ← one rule ID per line the skill MUST report; empty = clean pass
  validate.sh           ← static consistency check (copy verbatim from any existing skill)
```

`validate.sh` asserts every ID in `expected.txt` exists in the skill's Rule Catalog, and that `clean-*` cases have an empty `expected.txt`. Run it with `bash skills/<name>/evals/validate.sh`.

### Multi-tool adapters

Sources in `skills/<name>/SKILL.md` generate per-tool artifacts via `scripts/generate.sh`:

- `.cursor/rules/<name>.mdc` — Cursor (`globs:` derived from `paths:`, auto-attach)
- `AGENTS.md` — Codex (one file, all skills concatenated)
- `index.json` — machine-readable skill catalog (name, description, safety, paths, frameworks) via `scripts/generate-index.py`
- `FRAMEWORKS.md` — MITRE ATT&CK / NIST CSF 2.0 / D3FEND coverage table, inverted from each skill's `frameworks:` block

Install per tool: `./scripts/install.sh --claude|--cursor|--codex|--all`. See `README.md` Quick Start.

### Standard Review Output Format

All review skills produce output in this format:

```
BLOCKING — Must fix before [MR/deploy/merge]
[file:line] Issue → recommendation

ADVISORY — Should fix
[file:line] Issue → recommendation

Summary: X blocking issue(s), Y advisory issue(s).
```

## Adding a New Skill

1. Create `skills/<name>/SKILL.md` following the frontmatter format above (one directory per skill; co-locate `evals/`, references, scripts)
2. Register any new rule IDs in `rules/rule-ids.yaml` under the appropriate domain before using them in the skill
3. Write evals in `skills/<name>/evals/` and run `bash scripts/check-evals.sh`
4. Add eval cases under `skills/<name>/evals/cases/` — copy `validate.sh` verbatim from an existing skill (e.g. `skills/terraform/evals/validate.sh`)
5. Run `bash scripts/generate.sh` to refresh `.cursor/rules/<name>.mdc`, `AGENTS.md`, `index.json`, `FRAMEWORKS.md`
6. Add an entry to the skill table in `README.md` (the plugin auto-discovers any `skills/<name>/SKILL.md`)
7. Commit `skills/`, `rules/rule-ids.yaml`, `.cursor/rules/`, `AGENTS.md` — teammates pull and re-run `./scripts/install.sh --all`

## Adding a New MCP Server

Add an interactive block to `scripts/mcp.sh` using the `_ask` and `_mcp_installed` helpers already defined there. The block should call `claude mcp add-json` to register the server.

## Claude directory edition

Anthropic's plugin directory follows the `claude-directory` branch, not `main`. After each release, run `python3 scripts/build-directory-edition.py <empty folder>` and commit the result to that branch. Never edit the branch by hand. The build fails if the text goes over the directory's 500 KiB limit.

## Plugins

All plugins are in `config/plugins.txt`, installed by `install.sh`. Two line formats:

- `name@marketplace` — installed via `claude plugin install`
- `hub:github-org/repo` — installed via `npx claudepluginhub` (for plugins not on the official marketplace)

Non-default marketplaces go in `config/marketplaces.txt`.

## Key Conventions

- Skills restrict tools via `allowed-tools`. Review skills use only `Glob` and `Read`. Skills that run commands list scoped entries such as `Bash(terraform validate:*)`; bare `Bash` fails `scripts/check-skills.sh`
- `mcp.sh` is **sourced** (not executed directly) by `install.sh` — it must not use `#!/bin/bash` exit semantics that break the parent shell
- `scripts/set-aws-profile.sh` uses inline Python to patch `~/.claude/settings.json`; it updates `AWS_PROFILE` for `eks-mcp-server` and `billing-mcp-server`
- The `templates/CLAUDE.md` is a template to copy into project repos for always-on team context — it is not this repo's own CLAUDE.md
- The plugin ships two hooks via `hooks/hooks.json` (referenced from `plugin.json`): a `SessionStart` banner and a `PreToolUse` bash-guard that blocks destructive patterns (force-push, `git reset --hard`, `DROP TABLE`, `aws rds delete-db-*`, etc.). When adding new dangerous patterns to block, extend `hooks/bash-guard.sh`.
