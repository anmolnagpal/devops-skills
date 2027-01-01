# Changelog

All notable changes to this project are documented here.
The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

### Changed

- Field lessons, as principles and notes (no new rule IDs): `github-repo` auto-approvers
  pass an append-only record only with no deleted line, keep an owner on records already
  under an ownerless path, send every file with no `patch` to a person, and check the PR
  number in a file named after the PR; `github-actions` keeps one tool version across
  workflows that run on the same code; `terraform-plan-review` counts resources from plan
  addresses; `gitops` secret rotation steps check a CLI's default output; `owasp` adds
  regex and hand-written parser checks (diff-test, leading zeros, backtracking bounds).

## [3.0.1] - 2026-12-25

### Added

- `clawhub/`: source files for the 29 skills published on ClawHub, moved from
  `anmolnagpal/cloud-skills`. They are not part of the plugin.
- `.codex-plugin/plugin.json`, so Codex can install this repo as a plugin.
- `scripts/build-directory-edition.py` builds a Markdown-only edition with 16 skills
  for Anthropic's plugin directory, published on the `claude-directory` branch.
- A plugin icon.

### Changed

- Field lessons, as principles and notes (no new rule IDs): `github-repo` auto-approvers
  pass a short path allowlist (no longer a denylist), match paths the way CODEOWNERS
  does, are compared with CODEOWNERS both ways, pass change records only when added,
  trust only a signal the PR author cannot write, and update change-control docs with an
  ADR; `github-actions` ids from API responses are validated too, principle 9 removes a
  trigger's leftovers and comments any item left out of a list on purpose, and
  CICD-OPS-001 puts `concurrency` on jobs that skip by event and names the worst case of
  runs in different groups.

### Fixed

- Six ClawHub skills now tell people what to mask before they paste data.
  `bigquery-optimizer` no longer collects user emails, and `finops-report` no longer
  collects AWS account emails.

## [3.0.0] - 2026-12-25

Upgrade notes: the plugin is now called `devops-skills`. Run
`/plugin marketplace update devops-skills`, then
`/plugin install devops-skills@devops-skills`, or re-run the installer. Replace `/clouddrove:<skill>` with `/devops-skills:<skill>` in your own
prompts, docs and scripts. `npx skills`, Cursor and Codex installs keep their skill names.

### Changed (BREAKING)

- **Plugin renamed from `clouddrove` to `devops-skills`**, to match the repository name.
  Install with `/plugin install devops-skills@devops-skills`; skills are called as
  `/devops-skills:<skill>`. A `renames` entry in `marketplace.json` retires the old
  name on existing installs, so skills do not load twice. Skill names, rule IDs and
  `.clouddrove-waivers.yml` are unchanged.

### Added

- `kubernetes`: cluster upgrade reference (`references/cluster-upgrade.md`): one minor at a
  time, pre-flight for removed APIs (Pluto on manifests and rendered charts), add-on
  compatibility, node version skew, drain-blocking PDBs and upgrade notes, then the order
  of changes per environment (add-ons that must move first, control plane, remaining
  add-ons, node groups) with a health check between steps. EKS, AKS, GKE and
  self-managed notes.
- `docker`: "Fixing CVEs" in `references/registry.md`: baseline scan, base image bump on
  the same line pinned by digest, package and lockfile bumps only to a fixed version,
  before and after scans in the PR, one PR per image.
- `ansible`: new skill for playbooks, roles and inventories on hosts outside a cluster
  (app servers, bastions, k3s nodes). Reuses the clouddrove `ansible-role-*` roles from
  GitHub tags (the Galaxy namespace is split across two generations), uses the
  `k3s-io/k3s-ansible` collection for k3s, and keeps agents out of host access: they
  write, a person runs the first bootstrap, CI applies after that behind an approval
  environment. Rule IDs `ANS-*`, two bad fixtures and one clean.
- `ansible`: ANS-VAR-001 (a variable the caller reads after `include_role` that lives only
  in the included role's defaults, which `include_role` keeps private unless
  `public: true`) and ANS-IDEM-003 (tasks that change on every run by construction). The
  bootstrap handoff now requires a full second run with `changed=0`, and covers resuming
  with `--start-at-task` after `--check --diff` on slow links. A bad and a clean fixture.
- `kubernetes`: self-managed cluster reference (`references/self-managed.md`) for k3s, RKE2
  and kubeadm: AWS access through an IAM Roles Anywhere signing-helper sidecar (key only in
  the sidecar, never host networking), ECR pulls through the kubelet credential provider
  (and why a `crictl pull` test proves nothing), and `--disable-openapi-validation` for
  Helm over slow tunnels. New ARCH-SCAL-002 (HPA `maxReplicas` that cannot fit the nodes)
  and ARCH-HA-004 (integer PDB value passed to a chart that quotes it). A bad and a clean
  fixture.
- `github-actions`: CICD-FLOW-005 (production deploy in a private repository whose plan
  cannot have required reviewers: `workflow_dispatch` from main only, and the review names
  the missing approval as a risk) and CICD-PERM-005 (cluster deploy with an admin
  kubeconfig instead of a namespace-scoped deployer ServiceAccount). A bad and a clean
  fixture.
- Field lessons, as principles and reference notes (no new rule IDs):
  `github-actions` exact versions for tools fetched at run time, ids from repo files
  validated before an API path, write keys in an environment limited to `main`, checks
  that run on `pull_request` and cannot pass without their secret, reruns that finish
  the work, and `cancel-in-progress` only for cheap runs that re-read state;
  `kubernetes` deleting a chart leaves its release and secrets running;
  `gitops` one `SecretStore` per namespace is a boundary only with its own credentials;
  `owasp` secrets passed to a subprocess through `env`, and URL host allowlists checked
  the way a browser parses; `app-security-scan` scanner allowlists by file type, and
  local-only hooks named as such; `github-repo` CODEOWNERS and auto-approve denylists
  cover agent instructions, ADRs and runbooks together; `ansible` owner, group and mode
  on root-run files and their directories; `terraform-plan-review` drift versus a change
  merged and not yet applied.

### Fixed

- `ansible`: the ANS-SEC-003 text and its fixture no longer spell out a download piped into
  a shell, which the Paperclip skill import scanner rejects as remote execution even inside
  a rule description. The rule still catches it.
- Field lesson wording from review: `github-actions` principle 6 allows a read-only OIDC
  role on pull request jobs and points to CICD-FLOW-005 where the plan has no environment
  branch policies; `app-security-scan` allowlist example drops SVG (text, can hold a
  secret); `ansible` principle 7 sets owner and mode only on directories the role creates,
  checks system directories with `stat` and `assert`, and writes its example as YAML keys;
  `owasp` link parsing rejects a host with any character outside `[a-z0-9.-]`.

## [2.4.0] - 2026-12-08

### Added

- `terraform-module`: terraform-hc-modules (Hetzner Cloud) reference (`references/hetzner.md`):
  submodule layout, `create_<feature>` toggles, labels, versions, secure defaults and the
  label-driven release. A bad and a clean fixture; the clean one passes `terraform test`.
- `terraform-module`: `TFMOD-REL-001`, the pull request's release label or commit type is
  missing or lower than the change needs.
- `github-actions`: `CICD-OPS-006`, a reusable workflow call that cannot start (missing file
  or ref, or the caller grants fewer permissions than the called jobs request). Such runs end
  in `startup_failure` with 0 jobs and never show as a PR check. With an eval case.

### Changed

- `terraform-module`: the Azure reference gives the AVM-shaped interfaces
  (`private_endpoints`, `diagnostic_settings`, `lock`, `role_assignments`,
  `managed_identities`) as the target and the single-instance flags as the deprecation path.
  Releases are read from the repo's own signal: PR label in the az, do and hc orgs, commit
  type with semantic-release. `TFMOD-VER-003` is not reported when CI runs the module on the
  newest provider release.
- `github-actions`: reusable workflows from an owner the caller names as trusted, on a release
  tag, are not `CICD-PIN-001` findings. Third-party actions and branch refs still are.
- Review skills: when the caller names where findings go (a PR comment, an issue), the report
  goes there and no `docs/reviews/` file is proposed.
- `app-security-scan`: the committed-secrets fixtures are stored as `.env.fixture` and
  `deploy.key.fixture`, so installs no longer place a `.env` or a private key file in the skill
  folder. `run-behavioral-evals.sh` strips the suffix in a scratch copy before each case.

## [2.3.0] - 2026-12-08

### Added

- Google Cloud and DigitalOcean references for `terraform` (`references/gcp.md`,
  `references/digitalocean.md`), `kubernetes` (`references/gke.md`, `references/doks.md`) and
  `finops` (`references/gcp.md`, `references/digitalocean.md`), mapping the same rule IDs to
  each cloud's resources and arguments. Where a rule has no equivalent (Arm Droplets, spot on
  DOKS, CMEK when Google already encrypts), the reference says so instead of reporting it.
- `terraform` fixtures: a bad and a clean root for Google Cloud and for DigitalOcean.

### Fixed

- `terraform` clean Azure fixture had no diagnostic setting, so a live review correctly reported
  SEC-LOG-001 on a case meant to be clean. Found by the first live run of the cloud fixtures
  (`claude -p` against this tree): all six Azure, Google Cloud and DigitalOcean cases now pass
  (every expected ID found on bad cases, zero findings on clean cases).

### Changed

- The Clouds section of `terraform`, `kubernetes` and `finops` is a table of clouds, the
  signals that identify each, and its reference. Descriptions name the new clouds.
- README roadmap: Google Cloud and DigitalOcean supported in `terraform`, `kubernetes` and
  `finops`; `terraform-plan-review` and `github-actions` remain planned.

## [2.2.0] - 2026-12-08

### Added

- `terraform-module`: references for the clouddrove AWS (`references/aws.md`),
  terraform-do-modules (`references/digitalocean.md`) and terraform-gcloud-modules
  (`references/gcp.md`) families: labels module, standard variables, versions, outputs,
  secure defaults per resource and repository files. A bad and a clean fixture per cloud;
  the clean ones pass `terraform test` with mock providers and no credentials.

### Changed

- `terraform-module`: `TFMOD-TOG-001` accepts splat outputs (`x[*].id`, `join("", x[*].id)`);
  `TFMOD-TOG-002` accepts a family's toggle name (`module_enabled`). The Clouds section is a
  table of module families and the signals that identify them.
- README roadmap: DigitalOcean and Google Cloud started with `terraform-module`.

## [2.1.0] - 2026-12-08

### Changed

- **`terraform-wrapper-modules` renamed to `terraform-wrapper`** (released in 2.0.0 a few
  hours earlier). Strictly a breaking rename; it ships in a minor because 2.0.0 had been out
  for less than a day. If you already call `/clouddrove:terraform-wrapper-modules`, switch
  to `/clouddrove:terraform-wrapper`. Rule IDs are unchanged.
- The Terraform skills now split by what the repo is: `terraform` (root configurations),
  `terraform-plan-review` (plans), `terraform-module` (published modules) and
  `terraform-wrapper` (infra repos built from wrapped modules). Cloud detail lives in each
  skill's `references/<cloud>.md`.
- `terraform`: `TF-PROV-001` applies to root configurations only; module repos route to
  `terraform-module`.

### Added

- **`terraform-module` skill**: build and review reusable Terraform modules (structure,
  version floors instead of pins, the `enabled` toggle, outputs that survive a disabled
  module, secure variable defaults, standalone examples, `terraform test` with
  `mock_provider`, conventional-commit releases). `references/azure.md` covers the
  terraform-az-modules layout. New `TFMOD-*` rule IDs and fixtures; the clean fixture's
  tests pass under `terraform test` with no cloud credentials.
- `terraform-wrapper` has a Clouds section: AWS today, other clouds via
  `references/<cloud>.md`.

## [2.0.0] - 2026-12-08

Upgrade notes: update any `/clouddrove:<old-name>` you call (table below). Plugin
users run `/plugin marketplace update devops-skills`; `npx skills` users remove the
old names and add the new ones; Cursor users re-run the installer, which now removes
rules for renamed skills.

### Changed (BREAKING)

- **Ten skills renamed** to full, topic-first names. Each name is the folder, the
  `name:` field and the slash command, so update any `/clouddrove:<old>` you call:

  | Old | New |
  |---|---|
  | `tf` | `terraform` |
  | `tf-plan` | `terraform-plan-review` |
  | `wrapper-tf` | `terraform-wrapper-modules` |
  | `k8s` | `kubernetes` |
  | `ci` | `gitlab-ci` |
  | `github` | `github-repo` |
  | `deploy` | `deploy-readiness` |
  | `incident` | `incident-response` |
  | `appsec` | `app-security-scan` |
  | `logging` | `security-logging` |

  Unchanged: `adr`, `docker`, `finops`, `github-actions`, `gitops`, `observability`, `owasp`.
  Rule IDs are unchanged, so existing waivers and saved reports still match.

### Added

- **Azure support** in `terraform`, `terraform-plan-review`, `kubernetes` (AKS),
  `github-actions` (OIDC to Azure) and `finops`, as `references/azure.md` (`aks.md`)
  files that map the existing rule IDs to Azure. Each SKILL.md has a Clouds section
  saying when to load them. New Azure eval fixtures for terraform and github-actions.
- **`gitlab-repo` skill**: GitLab project settings audit (protected branches, merge
  request approvals, CODEOWNERS, protected environments, job token scope, pipeline
  variable override role, secret push protection, Renovate). Reuses the `REPO-*` IDs.
- **`vulnerability-management` skill**: CVE triage by CISA KEV, EPSS, CVSS,
  reachability and exposure; "are we affected by CVE-X"; scanner configuration and
  ignore-file review; end-of-life images and runtimes; SBOM and OpenVEX.
- New rule IDs: `REPO-PR-005/006`, `CICD-PERM-003/004`, `VULN-*`.
- **`llms.txt`**, generated with `index.json`, so chat assistants can find and fetch
  every skill. README section on using the skills from any AI tool, and a cloud
  roadmap (Google Cloud, DigitalOcean, Hetzner Cloud).
- ADR 0001: one skill per topic with a reference file per cloud, naming rules, and the
  public-repository rule.
- **agentskills.io conformance, enforced.** `scripts/check-agentskills.sh` (and a new CI gate) assert every skill meets the [agentskills.io](https://agentskills.io) open Agent Skills standard: `name` + `description` present, name lowercase-kebab ≤ 64 chars matching its directory and free of reserved vendor words, description ≤ 1024 chars, and no angle brackets in any frontmatter value. `scripts/agentskills-skill.schema.json` carries the schema. All skills conform, so the repo can be listed on agentskills.io.

### Changed

- Backlog spec drafts moved from `skills/specs/` to `_docs/specs/`, so installers no
  longer copy them as if they were a skill.
- `REPO-DEP-001/002` now cover any dependency update tool (Dependabot, Renovate).

### Fixed

- **Skills work when installed on their own** (#83). Fourteen skills linked to
  `../../_docs/REVIEW-REPORT.md`, which does not exist once the Skills CLI copies a
  single skill folder. Each now ships `references/review-report.md`, copied from the
  one source by `scripts/generate.sh` (and checked by `--check`). `check-skills.sh`
  now fails on any link that leaves a skill's folder.
- `scripts/generate.sh` removes Cursor rules for skills that no longer exist, so a
  rename does not leave a stale duplicate in `.cursor/rules/`, and
  `scripts/install-cursor.sh` removes the matching dangling links on install.
- Workflow names in nine eval fixtures restored after the rename changed them.
- Terraform plan review now checks actual JSON values for credential exposure
  regardless of sensitivity metadata. Added a marked-sensitive plaintext fixture
  and corrected the omitted-value control. Review findings name attribute paths
  without repeating secrets.
- **`mcp.sh` no longer crashes when no TTY is usable.** `_ask` guarded on `[ -e /dev/tty ]`, which passes on macOS even when opening `/dev/tty` fails with "Device not configured" (ssh without `-t`, and the shells Claude Code spawns); the read then aborted with `answer: unbound variable` under `set -u`. It now tests by actually opening `/dev/tty` and defaults `answer`, so non-interactive MCP setup skips cleanly as documented. Same defect class as the bash-3.2 install fix in #11.

## [1.5.0] — 2026-08-29

### Added

- **Framework mappings on 14 skills.** A `frameworks:` block in each security and infra skill's frontmatter maps it to MITRE ATT&CK (Enterprise), NIST CSF 2.0, and MITRE D3FEND. Two generated artifacts fall out of it: `index.json` (a machine-readable skill catalog) and `FRAMEWORKS.md` (coverage tables, technique to skills), both produced by the new `scripts/generate-index.py` and guarded by `scripts/generate.sh --check` the same way the Cursor/Codex adapters are. Across the 15 mapped skills: 24 ATT&CK techniques, 27 NIST CSF 2.0 subcategories, 15 D3FEND techniques.
- **A `logging` skill** — a read-only reviewer for security-relevant logging posture across Kubernetes and the cloud control plane: is the audit/access record on, complete, shipped off the node that wrote it, and tamper-resistant. Nine `LOG-*` rules span generic Kubernetes audit policy (including k3s/RKE2 `config.yaml`), GKE control-plane and Data Access logging, AKS diagnostic settings, AWS CloudWatch audit-log encryption, and cross-cloud sink immutability. It stays in its lane: AWS CloudTrail/flow-log/EKS-audit/S3-access IaC remains `tf`'s `SEC-LOG-*`, and retention/operability remains `observability`'s `OBS-LOG-*`. Ships 13 eval fixtures (bad and clean per platform); `LOG-K8S-001` was live-validated against a real k3s cluster.
- **Audit-trail integrity rules in `tf`.** `SEC-LOG-003` (a CloudTrail without `enable_log_file_validation`, or not multi-region), `SEC-LOG-004` (a repo-owned audit-log S3 bucket with no versioning and no Object Lock, so the trail is deletable), `SEC-LOG-005` (an `aws_eks_cluster` whose `enabled_cluster_log_types` omits `audit`), and `SEC-LOG-006` (an internet-facing ALB or internet-exposed S3 bucket with no access logging). These enforce the `T1562.008`/`T1070` techniques the skills are now mapped to but did not previously check.
- **README refresh.** A headline metric line, skills/rules/eval/framework badges, and a "Mapped to the frameworks" section that surfaces the coverage counts and links `FRAMEWORKS.md` and `index.json`.

- **A `workflow_dispatch` workflow for the behavioral evals** (`.github/workflows/behavioral-evals.yml`), defaulting to the trigger suite. Deliberately not scheduled: Tier-2 is run manually, triggers-first, and `_docs/EVAL-RESULTS.md` records both the reasoning and the cost that accepts. Takes either `CLAUDE_CODE_OAUTH_TOKEN` (from `claude setup-token`, uses a Claude subscription, no API account) or `ANTHROPIC_API_KEY`, and skips with a warning without either. Installs the plugin from the checkout, since the harness refuses a copy that does not match the tree.
- **`--repeat N` for pass@N.** Model output is non-deterministic, so one failing run cannot distinguish a flake from a regression. A case failing in some passes is a flake; one failing every pass is a regression.
- **The `planned` worklist is empty.** Every one of the 166 registry IDs is now either emitted by a skill (160) or declared `reserved` because it cannot be checked from files (6: five DNS/email records and one git-history scan). The final five: `CICD-FLOW-001` in both `github-actions` and `ci` (a deploy that does not depend on a *passing* test job, which stage ordering alone does not provide), `CICD-SCAN-002` and `CICD-SCAN-003` in `github-actions` (no dependency scanning; an image built and pushed with no scan between), and `ARCH-HA-002` plus `ARCH-SCAL-001` in `k8s` (no autoscaling on a request-serving workload; resources shaped so the only way to take load is a bigger pod).
- **Twelve rules implemented in total**, taking the `planned` worklist from 17 to 0. `appsec` gains `SEC-SEC-003` (a committed `.env` holding real values) and `SEC-SEC-004` (committed private key material), where the bad and clean fixtures differ only by a filename suffix. `tf` gains `ARCH-SPOF-001` (single-instance database in staging or prod), `TF-RES-002` (stateful resource with no `lifecycle` guard), `SEC-NET-003` (no subnet tiering), `COST-K8S-002` (on-demand-only node group), and `TF-QUAL-002` (module directory with no README, in a repo-shaped fixture since the rule is about a directory).
- **False-positive exclusions for `finops` and `deploy`**, the last two review skills without any. `finops` gets six, and states the inversion that matters: a cost finding is an opportunity, so an uncertain one should be reported with its uncertainty rather than suppressed, which is the opposite of the review skills. `deploy` gets five, the first being that it must never substitute its own reading of an artifact for the skill that owns it, since that is how a gate starts disagreeing with the skills it aggregates.
- **`.gitignore` now covers private key material** (`*.pem`, `*.key`, `*.p12`, `*.pfx`, `*.jks`, `id_rsa`, `id_ed25519`, `id_ecdsa`). This repo ships a skill that flags a committed private key and had no rule against committing one itself.

- **Four rules the Terraform reviewer should have had from the start**, promoted out of the `_unemitted.planned` worklist: `SEC-PUB-001` (public bucket via ACL, policy `Principal: "*"`, or a missing/partial `aws_s3_bucket_public_access_block`), `TF-STATE-003` (a committed `.tfstate`), `SEC-LOG-001` (no CloudTrail, or a trail with logging disabled), and `SEC-LOG-002` (a VPC defined here with no flow log). Three fixtures, including a clean case that is the same configuration done correctly resource for resource, so the pair isolates what each rule keys on. Both absence rules carry an exclusion requiring the configuration to be visible before their absence may be claimed, matching how `SEC-K8S-004` and the `OBS-*` rules are scoped.
- **`.gitignore` negation for eval state fixtures.** `TF-STATE-003` detects a committed `.tfstate`, so proving it needs one, and `*.tfstate` on line 2 would have excluded the fixture. The case would have shipped without its input and failed for everyone but the author.

### Fixed

- **Install on macOS default bash 3.2 (#11).** macOS ships only bash 3.2, where expanding an empty array as `"${arr[@]}"` under `set -u` errors with "unbound variable" (fixed upstream in bash 4.4). `install.sh` and `bootstrap.sh` both hit it whenever no optional flags were passed, aborting every macOS install. Both call sites now use `${arr[@]+"${arr[@]}"}`, which expands to nothing on an empty array. `bootstrap.sh` also stopped trusting `[ -r /dev/tty ]`, which passes in non-interactive SSH sessions on macOS where the subsequent open fails with "Device not configured"; it now tests by actually opening `/dev/tty`, and an empty tool selection is rejected with a clear message instead of an array crash.
- **`SEC-SEC-002` moved from `planned` to `reserved`.** A git-history scan cannot be tested by fixture: an eval case directory sits inside this repo's history and cannot carry its own. Implementing it would have broken the property that every catalog rule has a fixture behind it, so it is now declared unfixturable with that reason, alongside the DNS and email rules.
- **The harness content hash now covers `references/` and skill-root `.md` files**, not just `SKILL.md`. Those ship with the plugin and can drift the same way.
- **`SEC-PUB-001` no longer fires on the absence of `aws_s3_bucket_public_access_block`.** As first written it did, which is factually wrong: AWS has enabled Block Public Access on new buckets by default since April 2023, so a bucket with no block resource and no public grant is private. The rule would have flagged every plain private bucket as a BLOCKING public-exposure finding. It now requires affirmative exposure (a public ACL, a `Principal: "*"` policy, or a block resource explicitly setting a flag `false`). Caught by a Tier-2 run before release.
- **The eval harness now compares content, not just versions.** `claude plugin update` is a no-op when the version has not moved, so an edited skill body can sit in the tree while the installed copy serves the old text. That happened during the first `--triggers` run and a re-run would have measured the unfixed skills. The guard hashes every `skills/*/SKILL.md` in both places and names the reinstall that actually fixes it.
- **`check-prompts.sh` rejects a phrase present in both prompt sections.** It fails whichever way the model answers, so the suite can never go green and the failure reads as a skill defect. Cost a real debugging detour when a deletion missed by three words left `"review my infra"` in both of `tf`'s lists.

## [1.4.1] — 2026-07-29

### Added

- **`scripts/check-versions.sh`** (new CI gate) asserts `plugin.json`, `marketplace.json`, and `CHANGELOG.md` agree on the version. This drift really happened: `plugin.json` said 1.3.0 while no `v1.3.0` tag existed and `v1.2.0` was tagged but never released, so the release badge advertised a version two releases old. The marketplace plugin entry now carries an explicit `version` so the two files cannot silently diverge.
- **Trigger-phrase evals** (new CI gate). Fixture evals prove a skill's rules fire; nothing proved the skill gets *loaded*, and the `description` is the only text the model reads when deciding. Every skill now ships `evals/prompts.md` with at least four positive prompts in the words someone would type, plus negative prompts for skills whose scope overlaps another's (`tf` against `wrapper-tf`, `appsec` against `owasp`, `observability` against `incident`, and five more pairs). Each negative prompt names where it should go instead, so a failure says which skill over-triggered. `scripts/check-prompts.sh` enforces the shape; `run-behavioral-evals.sh --triggers` runs them against the model.
- **`scripts/validate.sh`** runs all six free checks in CI's order, so "did I break anything" has one command instead of five.
- **`templates/skill/`** is a copyable starting point: frontmatter with `safety`, the standard sections, the suppression and false-positive-exclusion scaffolding, and a delete-me PR checklist. Previously the format was documented in `CONTRIBUTING.md` but nothing was copyable.

- **Every registry rule ID must now be emitted by a skill or declared unemitted.** `check-rule-ids.sh` previously printed a silent `note: 22 registry ID(s) not referenced by any skill` and passed. Dead vocabulary reads as coverage, so the note is now a FAIL unless the ID is declared under `_unemitted` in `rules/rule-ids.yaml`: `reserved` for the five that need a live DNS query and belong to auditkit's external-surface auditor, `planned` for the seventeen that are implementable from files and now name the skill that should own them. The check also fails if an ID is both emitted and declared, or if a declaration names an ID that no longer exists.

- **First Tier-2 behavioral eval run, recorded in `_docs/EVAL-RESULTS.md`.** 60/63 cases passed, and all three failures were defects in the evals or the skills rather than model misbehavior: an expectation that was impossible to satisfy (an absence-finding from a single-file fixture, green in CI since PR #12 because Tier-1 never runs a skill), and two false positives where the model was right and the fixture encoded an assumption the skill never stated. Zero false positives across the 22 `clean-*` cases once corrected.
- **`run-behavioral-evals.sh` now asserts the installed plugin version matches `plugin.json`.** The first run started with 1.3.0 installed against a 1.4.0 tree, which would have silently skipped every skill added in 1.4.0 while appearing to pass. A green run against a stale install is worse than no run.

### Changed

- **The bash-guard hook now states its own limits.** It matches command text, so a variable holding a flag, an alias, or a here-doc fed to `sh` gets past it. It prevents accidents, not attacks, and the header and README now say so rather than implying a boundary it does not provide. Claude Code's `sandbox` setting is named as the real control.
- **README docs table is now a reader-role router** ("You are / Read") rather than a file list.
- Plugin and marketplace descriptions refreshed: they still advertised 13 skills and omitted GitOps, observability, incident response, and plan review.

## [1.4.0] — 2026-07-29

### Added

- **Four new skills**, taking the set from 13 to 17:
  - **`observability`** — centralized logging, log retention, metrics collection, alerting, tracing, dashboards, SLO/SLI and burn-rate alerts. Fills the seven `OBS-*` IDs that were registered but unused. Built around tracing `PrometheusRule` labels through the Alertmanager route tree to a real receiver, since rules that match only the default `null` receiver are the common way a team believes it has alerting and does not.
  - **`tf-plan`** — reviews `terraform show -json` output rather than `.tf` source: destroys and replacements of data-bearing resources, secrets readable in plan output, out-of-band drift, blast radius, and whether apply is bound to the reviewed plan artifact. Six new `TF-PLAN-*` IDs, deliberately separate from `TF-*` because the existing rules are properties of source while these are properties of a diff against live state. Read-only with no Bash: producing a plan needs live cloud credentials, and an advisory reviewer should not hold them.
  - **`gitops`** — Argo CD and Flux: mutable source refs, AppProject wildcard grants, unguarded auto-prune (`prune` plus `allowEmpty`, the configuration behind most "Argo deleted my namespace" incidents), sync waves, `selfHeal` drift enforcement, per-environment separation. Six new `CICD-GITOPS-*` IDs plus four reused.
  - **`incident`** — runbooks, incident readiness audit before a rotation starts, severity and escalation model, blameless postmortems. Registers no new rule IDs: incident readiness is the existing documentation, alerting, and recovery rules asked at a different moment.
- **Workload security checks in `k8s`** — `SEC-K8S-002`/`003`/`004`/`006`/`007`, six registered-but-unused IDs now emitted: host namespaces and `hostPath`, RBAC wildcards and `cluster-admin` bindings, namespace network segmentation, service exposure, and API-token or env-secret exposure. `SEC-K8S-005` is deliberately excluded and the reason recorded in the catalog, since it duplicates `COST-K8S-001` on the same line of YAML.
- **Enforced `safety` frontmatter on every skill** (`read-only` / `runs-commands` / `writes-files`). `check-skills.sh` derives the correct value from `allowed-tools` and fails on a mismatch, so a skill that quietly gains `Write` cannot keep claiming read-only.
- **`npx skills` install path documented** — `npx skills add anmolnagpal/devops-skills` already enumerates every skill against the existing layout, so this documents working behavior rather than adding an integration.
- **Persisted review reports** — `_docs/REVIEW-REPORT.md` defines a report format (machine-readable frontmatter, one table row per finding, a suppressions-honored section, and a mandatory "not assessed" section) plus the `docs/reviews/<skill>-<date>.md` path convention. Review skills stay `read-only`: they produce the content and name the path, and the session performs the write, so no skill gains `Write` and the enforced read-only guarantee is unaffected.
- **Reference docs for the new skills** — depth-on-demand material in `skills/<name>/references/`: force-replacement attribute tables and the `terraform show -json` field guide for `tf-plan`, PromQL patterns and SLO/burn-rate arithmetic for `observability`, failure-mode diagnosis and a secrets decision table for `gitops`, and postmortem language guidance for `incident`.
- **Eval rule coverage at 100%** — every one of the 145 catalog rules across 11 suites now has at least one fixture claiming it should fire, up from 56%. Nine new cases, five of them repo-shaped directories, since absence rules and cross-file rules (`CDTF-STATE-001`, `CICD-OPS-005`, the `OBS-*` absence set) cannot be tested from a single file.
- **`META-SUP-001` proven in every suite** — the rule was in eleven catalogs with no fixture behind it, and the semantics were undefined. Every inline-suppression skill now states that a suppression missing its reason doesn't suppress anything, matching the wording `finops` and `github` already used for waiver files, with a fixture per suite.

### Changed

- **README restructured** as a user-facing document: skills grouped by category instead of one flat 13-row list, a Mermaid diagram documenting how skills relate (`wrapper-tf` supersedes `tf`, `deploy` aggregates artifact skills, `github`/`finops` share a waiver file, `appsec` escalates to `owasp`), six install paths (plugin, one-liner, npx skills, clone, submodule pin, fork-and-customize), a table of contents, and new Versioning, Contributing, and License sections. The `templates/CLAUDE.md` project-context step moved up from the tail of the doc to its own section, since every skill reads it.
- **README cut to 120 lines** (from 497). Nine sections: install, what a skill is, the catalog, how to ask, what output looks like, three things worth knowing, what else ships, a docs index, license. Reference material moved out rather than trimmed: `_docs/ARCHITECTURE.md` (how skills relate, rule-ID contract, severity models, safety labels, project context, plugins, MCP, versioning), `_docs/INSTALL.md` (all six paths and what lands on your machine), and the repository layout into `CONTRIBUTING.md` where the rest of the maintainer content already lives.
- **README reading order** — the skill catalog and a new "Using them" section with real example prompts now sit above installation, the seven per-category tables collapse into one table with a category column and per-skill links, the four secondary install paths fold into a details block, and a short explainer of what a skill is was added for readers new to the concept.
- **Maintainer docs moved to `CONTRIBUTING.md`**: skill file format, rule-ID registration, eval cases, the six CI gates, the Tier-2 behavioral eval harness, and the add-a-plugin / add-an-MCP-server steps now live there instead of interleaved with user-facing README content.

### Fixed

- README rule-ID count was stale (141); the registry now holds 166 IDs across 10 domains and the README tracks it.
- **`tf-plan` assumed a top-level `backend` key in `terraform show -json` output, which does not exist.** The skill now derives the target environment from `variables`, the workspace, resource tags, or module addresses, and says so explicitly; the five plan fixtures were corrected to match real plan output.
- Eval fixtures used literals matching real provider secret formats (`sk_live_…`, `ghp_…`), which GitHub push protection correctly blocks. Replaced with inert values under the same revealing key names, so the fixtures still prove detection without tripping the scanner. `CONTRIBUTING.md` now states the rule.
- Removed a duplicate `/skill-creator` row from the skill table and a stale GitLab-403 authentication note (the repo is on GitHub).

## [1.3.0] — 2026-07-07

### Added

- **New `appsec` skill** — dependency audit (runs the real ecosystem audit tool: `npm audit`, `pip-audit`, `govulncheck`, `cargo audit`, etc. against the actual lockfile, not a memorized known-bad-version list), missing security headers, and CORS wildcard misconfiguration. Fills previously-registered but unused `SEC-APP-001/002`, `SEC-DEP-001`.
- **IAM checks in `tf` and `wrapper-tf`** — `SEC-IAM-001` (wildcard action/resource) and `SEC-IAM-003` (MFA not enforced, excluding service roles).
- **Repo hygiene checks in `github`** — `REPO-DOC-001` (no README), `REPO-DOC-002` (no CONTRIBUTING/runbook), `REPO-TEST-001` (no test coverage), as local Glob-based file checks alongside the existing gh-api AUDIT flow.

## [1.2.1] — 2026-07-07

### Fixed

- `hooks/hooks.json` was missing its required top-level `hooks` wrapper key, so the plugin's `SessionStart` banner and `PreToolUse` bash-guard silently failed to load (`claude plugin list` reported `failed to load`). Both hooks now register correctly.

## [1.2.0] — 2026-07-05

### Added

- **Tier-2 behavioral eval harness** (opt-in) for live skill validation against real fixtures, plus fixed unanchored regex matching and non-deterministic fixture selection.
- **Named false-positive exclusion lists** and a quote-line requirement added across all file-review skills (docker, k8s, github, wrapper-tf, owasp, finops).
- **Suppression mechanism parity** across review skills: inline suppression support for OWASP and deploy, waiver-file mechanism for GitHub audit and FinOps.
- **CDTF-MOD-007/008** — restored two wrapper-module checks (missing required files, unthreaded variables) lost in earlier cleanup, with full catalog/checklist/registry entries.
- **Deploy readiness-gate transparency** — the READINESS gate now reports which artifact skills actually ran and returns INCOMPLETE rather than silently claiming READY when artifacts are skipped.
- `SEC-DNS-001..003`, `SEC-EMAIL-001..002` (external-surface auditor), `SEC-K8S-002..007` (k8s workload security) rule IDs.

### Fixed

- Registry drift on `CDTF-MOD-001..006` between the canonical registry and the wrapper-tf skill.
- Docker FP-exclusion #4 severity contradiction, k8s exception clause too narrow in scope, GitHub FP-exclusion contradictory wording.
- Dead Bash grant on the deploy skill; its rule-reuse mechanism made concrete.

## [1.1.0] — 2026-06-10

### Added

- **Canonical rule-ID registry** (`rules/rule-ids.yaml`) — single source of truth for the 141-ID shared vocabulary the review skills emit, so this repo and the auditkit audit engine never drift on what a rule ID means. New `Rule IDs` CI job (`scripts/check-rule-ids.sh`) asserts every rule ID used in any skill's catalog exists in the registry (framework/control IDs like `SOC2-*`, `CIS-*` are allowed without entries).

## [1.0.1] — 2026-06-10

### Changed

- **Packaged as a Claude Code plugin.** Skills now ship as the `clouddrove` plugin, served from this repo acting as its own marketplace (`.claude-plugin/marketplace.json` + `.claude-plugin/plugin.json`). Skill sources moved from flat `skills/<name>.md` to `skills/<name>/SKILL.md` directories (evals/references co-located). Claude Code commands are now namespaced `/clouddrove:<skill>` with a native `(clouddrove)` label — replacing the per-skill symlink install.
- `install-claude.sh` now runs `claude plugin marketplace add <repo>` + `claude plugin install clouddrove@devops-skills` instead of symlinking each skill. `generate.sh` reads `skills/<name>/SKILL.md`. Install without cloning: `/plugin marketplace add anmolnagpal/devops-skills` then `/plugin install clouddrove@devops-skills`.
- **Hooks ship inside the plugin.** `session-banner` (SessionStart) and `bash-guard` (PreToolUse) are now registered via `hooks/hooks.json` using `${CLAUDE_PLUGIN_ROOT}`, so they travel with the plugin. `install-claude.sh` migrates older installs: removes the standalone `~/.claude/hooks/devops-skills` symlinks and strips their stale `settings.json` entries so hooks don't double-fire. Template `settings.json` no longer wires hooks.
- **Skill frontmatter lint** (`scripts/check-skills.sh`, new CI job): asserts every `skills/<name>/SKILL.md` has a `name` matching its directory and a non-empty `description`. Fixed `owasp` whose `name` was `owasp-security`.
- Renamed the `clouddrove-tf` skill to **`wrapper-tf`** → `/clouddrove:wrapper-tf` (no more redundant `/clouddrove:clouddrove-tf`). `CDTF-*` rule IDs unchanged.

## [0.0.1] — 2026-05-14

First public release.

### Added

- **Multi-tool architecture.** One canonical source per skill in `skills/*.md`; `scripts/generate.sh` emits Cursor `.cursor/rules/*.mdc` and Codex `AGENTS.md`. All three tools (Claude Code, Cursor, Codex) stay in sync from a single edit.
- **Flag-driven installer.** `scripts/install.sh` accepts `--claude`, `--cursor`, `--codex`, `--all`, plus `--global`/`--project <path>` for scope and `--no-mcp`/`--no-plugins` to gate Claude-only side effects. Per-tool adapters in `scripts/install-{claude,cursor,codex}.sh`.
- **9 skills:**
  - `/tf` — Terraform review, scaffolding, version upgrades
  - `/k8s` — Kubernetes / Helm review and scaffolds for EKS
  - `/ci` — GitLab CI/CD pipeline review and scaffolds
  - `/github-actions` — GitHub Actions workflow review, security hardening, scaffolds (OIDC, action pinning)
  - `/github` — GitHub repo hygiene: settings audit, CODEOWNERS, branch protection, releases
  - `/docker` — Dockerfile review, image optimization, Compose, registry
  - `/finops` — AWS cost optimization, waste detection, Savings Plans / RIs, EKS cost
  - `/owasp-security` — OWASP Top 10:2025, ASVS 5.0, Agentic AI risks
  - `/skill-creator` — Build, test, and iterate new skills
- **Reference content and helper scripts** for `docker` and `finops` skills (`skills/docker/`, `skills/finops/`).
- **Backlog spec drafts** in `skills/specs/` (aws/azure/gcp × cost/security and kubernetes cost/security) — promote into runnable skills as needed.
- **Curated Claude plugin set** via `config/plugins.txt`: `terraform-code-generation@hashicorp`, `terraform-module-generation@hashicorp`, `claude-mem@thedotmack`, `engineering-workflow-skills@mhattingpete-claude-skills`, `superpowers@claude-plugins-official`, `caveman@caveman`.
- **Bun runtime auto-install** (macOS via the `oven-sh/bun/bun` brew tap; Linux via the official curl installer) so `claude-mem` works without a manual setup step.
- **MCP server installer** (`scripts/mcp.sh`) for Kubernetes, EKS, AWS Billing, Atlassian, gated by `--no-mcp`.
- **AWS profile switcher** (`scripts/set-aws-profile.sh`) for AWS-aware MCP servers.
- **Docker-based install harness** in `_test/` plus a GitHub Actions workflow (`.github/workflows/test.yml`) running it on every push and PR, with extra jobs for adapter-sync drift and ShellCheck.
- **GitHub repo polish:** Dependabot config, PR/issue templates, branch protection ruleset on `main`, `CONTRIBUTING.md`, `SECURITY.md`, MIT `LICENSE`.
- **Project-level CLAUDE.md template** in `templates/` with a Git workflow policy section (no direct push to `main`, no AI co-author trailers, PR-first).

### Notes

- Bootstrap one-liner falls back to default install dir when no TTY is available, so `curl … | bash` and SSH (without `-t`) both work.
- Generated adapters (`.cursor/rules/*.mdc`, `AGENTS.md`) are committed and CI enforces they stay in sync with the canonical `skills/*.md` sources.

[Unreleased]: https://github.com/anmolnagpal/devops-skills/compare/v3.0.1...HEAD
[3.0.1]: https://github.com/anmolnagpal/devops-skills/compare/v3.0.0...v3.0.1
[3.0.0]: https://github.com/anmolnagpal/devops-skills/compare/v2.4.0...v3.0.0
[2.4.0]: https://github.com/anmolnagpal/devops-skills/compare/v2.3.0...v2.4.0
[2.3.0]: https://github.com/anmolnagpal/devops-skills/compare/v2.2.0...v2.3.0
[2.2.0]: https://github.com/anmolnagpal/devops-skills/compare/v2.1.0...v2.2.0
[2.1.0]: https://github.com/anmolnagpal/devops-skills/compare/v2.0.0...v2.1.0
[2.0.0]: https://github.com/anmolnagpal/devops-skills/compare/v1.5.0...v2.0.0
[0.0.1]: https://github.com/anmolnagpal/devops-skills/releases/tag/v0.0.1
