# devops-skills

> DevOps review and scaffolding skills for **Claude Code**, **Cursor**, and **Codex**. Terraform, Kubernetes, Docker, CI/CD, GitOps, AWS cost, security, observability, incidents. One source, three tools, no prompt copy-pasting.

[![test](https://github.com/anmolnagpal/devops-skills/actions/workflows/test.yml/badge.svg)](https://github.com/anmolnagpal/devops-skills/actions/workflows/test.yml)
[![release](https://img.shields.io/github/v/release/anmolnagpal/devops-skills?label=release)](https://github.com/anmolnagpal/devops-skills/releases)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](LICENSE)
![Claude Code](https://img.shields.io/badge/Claude_Code-plugin-orange)
![Cursor](https://img.shields.io/badge/Cursor-rules-blue)
![Codex](https://img.shields.io/badge/Codex-AGENTS.md-green)

![skills](https://img.shields.io/badge/skills-18-brightgreen)
![rule IDs](https://img.shields.io/badge/rule_IDs-179-blue)
![eval fixtures](https://img.shields.io/badge/eval_fixtures-97-green)
[![frameworks](https://img.shields.io/badge/mapped-MITRE_ATT%26CK_·_NIST_CSF_2.0_·_D3FEND-8A2BE2)](FRAMEWORKS.md)
[![agentskills.io](https://img.shields.io/badge/agentskills.io-conformant-0aa)](https://agentskills.io)

**17 skills · 179 stable rule IDs · 97 eval fixtures · mapped to MITRE ATT&CK, NIST CSF 2.0 & D3FEND.** Findings are tested against fixtures, not asserted, and one rule was [live-validated against a real k3s cluster](skills/security-logging/SKILL.md).

## Install

Claude Code, no clone:

```text
/plugin marketplace add anmolnagpal/devops-skills
/plugin install clouddrove@devops-skills
```

Everything (Cursor rules, Codex `AGENTS.md`, team plugins, MCP servers):

```bash
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/anmolnagpal/devops-skills/main/scripts/bootstrap.sh)" -- --all
```

Re-run the same command to update. [Four more install paths →](_docs/INSTALL.md) (npx skills, SSH clone, submodule pin, fork)

## What is a skill?

A markdown file that teaches your coding agent one job properly: what to check, in what order, and what to say about it. Installed once, the agent picks the right one itself when you open a matching file or ask a matching question.

## The 17 skills

| | Skill | What it does | Auto-triggers on |
|---|---|---|---|
| **IaC** | [`terraform`](skills/terraform/SKILL.md) | Terraform review, scaffolding and provider upgrades for AWS and Azure | `**/*.tf`, `**/*.tfvars` |
|  | [`terraform-wrapper-modules`](skills/terraform-wrapper-modules/SKILL.md) | CloudDrove wrapper-module pattern, SOC2/GDPR control mapping. Supersedes `terraform` on these repos | `_modules/**/*.tf`, `environments/**/*.tf` |
|  | [`terraform-plan-review`](skills/terraform-plan-review/SKILL.md) | Reviews the **plan**, not the source: what this apply destroys, replaces, or leaks | `**/tfplan*.json` |
| **Containers** | [`kubernetes`](skills/kubernetes/SKILL.md) | Helm values review and scaffolding, workload and RBAC security (EKS, AKS) | `**/values*.yaml`, `**/Chart.yaml` |
|  | [`docker`](skills/docker/SKILL.md) | Dockerfile review, image size, Compose, registry workflows | `**/Dockerfile`, `**/docker-compose*.yml` |
| **CI/CD** | [`github-actions`](skills/github-actions/SKILL.md) | Workflow review and hardening (OIDC to AWS and Azure, SHA pinning, injection) | `**/.github/workflows/*.yml` |
|  | [`gitlab-ci`](skills/gitlab-ci/SKILL.md) | GitLab CI pipeline review and Terraform/Helm scaffolds | `**/.gitlab-ci.yml` |
|  | [`gitops`](skills/gitops/SKILL.md) | Argo CD and Flux: mutable refs, wildcard AppProjects, unguarded auto-prune, sync waves | `**/argocd/**`, `**/flux-system/**` |
| **Source control** | [`github-repo`](skills/github-repo/SKILL.md) | GitHub repo settings: rulesets, CODEOWNERS, Dependabot, secret scanning, releases | `**/CODEOWNERS`, `**/.github/dependabot.yml` |
|  | [`gitlab-repo`](skills/gitlab-repo/SKILL.md) | GitLab project settings: protected branches, MR approvals, job token scope, secret push protection, Renovate | `**/.gitlab/CODEOWNERS`, `**/renovate.json` |
| **Security** | [`owasp`](skills/owasp/SKILL.md) | OWASP Top 10:2025, ASVS 5.0, Agentic AI risks. Severity judged by exploitability | manual |
|  | [`app-security-scan`](skills/app-security-scan/SKILL.md) | Dependency audit via the real ecosystem tool, security headers, CORS | manual |
|  | [`vulnerability-management`](skills/vulnerability-management/SKILL.md) | CVE triage by KEV, EPSS and reachability; "are we affected by CVE-X"; scanner ignores, EOL images, SBOM and VEX | `**/.trivyignore*`, `**/.grype.yaml` |
| **Observability** | [`observability`](skills/observability/SKILL.md) | Logging, retention, metrics, alerts that actually page a human, tracing, SLOs | `**/prometheus*.y*ml`, `**/alertmanager*.y*ml` |
|  | [`security-logging`](skills/security-logging/SKILL.md) | Audit/access-log posture across k8s (incl. k3s/RKE2), GKE, AKS, and CloudWatch: is it on, complete, off-host, and tamper-proof | `**/audit-policy*.yaml`, `**/kube-apiserver*.yaml` |
| **Cost** | [`finops`](skills/finops/SKILL.md) | AWS and Azure waste detection, right-sizing, Savings Plans/RIs, EKS cost | manual |
| **Delivery** | [`deploy-readiness`](skills/deploy-readiness/SKILL.md) | Rollout strategy, production-readiness gate, rollback playbook | manual |
|  | [`incident-response`](skills/incident-response/SKILL.md) | Runbooks that work at 03:00, on-call readiness, blameless postmortems | `**/docs/runbooks/*.md` |
|  | [`adr`](skills/adr/SKILL.md) | Capture architectural decisions as structured ADRs | `**/docs/adr/*.md` |

## Using them

Ask in your own words. Nothing to memorize.

```text
"review my terraform before I raise the MR"
"is this plan safe to apply to prod?"        → reads tfplan.json, tells you what it destroys
"why is it replacing my database?"
"review my helm values for prod"
"do my alerts actually reach anyone?"        → traces the route to a real receiver
"write a runbook for the checkout API"
"where is my AWS bill going?"
"review this before I put it on-call"
"/clouddrove:app-security-scan"                          → explicit, when you want a specific skill
```

[More prompts per skill →](_docs/CHEATSHEET.md)

## What the output looks like

Every review answers in the same shape, each finding carrying a stable rule ID and a `file:line`:

```text
BLOCKING — Must fix before MR
[main.tf:14] TF-STATE-001 No remote backend — state would live on a laptop
  → add a `backend "s3"` block with DynamoDB state locking
[rds.tf:31] TF-VAR-001 Hardcoded DB password in `default` → move to a variable,
  mark `sensitive = true`, source from AWS Secrets Manager

ADVISORY — Should fix
[s3.tf:8] TF-RES-001 Bucket missing required tags (Environment, Team, ManagedBy)

Summary: 2 blocking issue(s), 1 advisory issue(s).
```

Those rule IDs are the point. All 179 live in [`rules/rule-ids.yaml`](rules/rule-ids.yaml), CI rejects any a skill invents, and the [auditkit](https://github.com/clouddrove-ci/auditkit) audit engine reads the same registry, so an inline finding and a deep-audit finding are the same finding.

## Mapped to the frameworks

Every security and infra skill declares which controls it enforces, in a `frameworks:` block that generates a machine-readable [`index.json`](index.json) and a coverage table in [`FRAMEWORKS.md`](FRAMEWORKS.md). Across the 15 mapped skills:

| Framework | Coverage |
|---|---|
| [MITRE ATT&CK](https://attack.mitre.org/) (Enterprise) | 24 techniques |
| [NIST CSF 2.0](https://csrc.nist.gov/pubs/cswp/29/the-nist-cybersecurity-framework-20/final) | 27 subcategories |
| [MITRE D3FEND](https://d3fend.mitre.org/) | 15 techniques |

So "which of my controls does this skill actually check" is a lookup, not a guess. [Full table →](FRAMEWORKS.md)

Ask to save a review and you get a [diffable markdown report](_docs/REVIEW-REPORT.md) under `docs/reviews/`.

## Three things worth knowing

**Skills read your project context.** Copy `templates/CLAUDE.md` into a repo once and every skill knows your AWS accounts, Terraform backend, and conventions before it reviews anything.

**Every skill declares what it can touch.** `read-only`, `runs-commands`, or `writes-files` in frontmatter, and CI fails if the label disagrees with the skill's tool list. Ten of the eighteen cannot modify your repo at all. The bundled bash-guard hook blocks destructive commands too, though it stops accidents rather than attacks: it matches command text, so it is a speed bump, not a boundary.

**Findings are tested, not asserted.** 97 fixtures across 15 skills exercise the catalog, and the last live run scored [60/63 with every failure being a bad expectation rather than a bad skill](_docs/EVAL-RESULTS.md). Each skill also ships trigger-phrase evals, because a skill with a weak description never loads at all and no rule test would notice.

## Also in the box

Six team plugins (HashiCorp Terraform generation, claude-mem, superpowers, caveman, engineering-workflow-skills) and five MCP servers (live Kubernetes, EKS ops, AWS Cost Explorer, Jira/Confluence, Outline). Both installed by the `--all` one-liner. [Details →](_docs/ARCHITECTURE.md#plugins)

## Docs

| You are | Read |
|---|---|
| Trying it for the first time | [CHEATSHEET.md](_docs/CHEATSHEET.md) — a prompt per skill |
| Installing it for a team | [INSTALL.md](_docs/INSTALL.md) — six paths, and what lands on your machine |
| Wondering why a finding says what it says | [ARCHITECTURE.md](_docs/ARCHITECTURE.md) — rule IDs, severity models, safety labels |
| Saving reviews as files | [REVIEW-REPORT.md](_docs/REVIEW-REPORT.md) — the report format and path convention |
| Adding a skill or a rule | [CONTRIBUTING.md](CONTRIBUTING.md) — repo layout, evals, the CI gates |
| Wondering whether the skills actually work | [EVAL-RESULTS.md](_docs/EVAL-RESULTS.md) — the last live run, and what it found |
| Upgrading | [CHANGELOG.md](CHANGELOG.md) — every release, semver |
| Reporting a vulnerability | [SECURITY.md](SECURITY.md) |

## License

MIT — see [LICENSE](LICENSE).
