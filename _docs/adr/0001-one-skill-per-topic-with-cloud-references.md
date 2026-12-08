# 1. One skill per topic, with a reference file per cloud

- Status: accepted
- Date: 2026-12-08

## Context

Through 1.x every infrastructure skill was written for AWS. Azure, Google Cloud,
DigitalOcean and Hetzner Cloud users asked for the same reviews. Two layouts were
possible:

1. A skill per cloud and topic (`terraform-aws`, `terraform-azure`, `terraform-gcp`, ...).
2. One skill per topic, with cloud detail in `skills/<skill>/references/<cloud>.md`.

Skill names were also short (`tf`, `k8s`, `ci`, `github`, `deploy`). Short names
collide with ordinary words in prompts and do not say what the skill covers.

## Decision

- **One skill per topic.** Cloud detail goes in `references/<cloud>.md` (AKS is
  `references/aks.md` because the Kubernetes skill is about the cluster product).
- **Same rule IDs on every cloud.** A reference maps each catalog ID to that cloud's
  resources and arguments. It does not add a parallel catalog. A cloud-only check that
  has no equivalent gets a new ID in `rules/rule-ids.yaml` like any other rule.
- **Detection, not configuration.** Each SKILL.md has a Clouds section that says which
  signals (provider source, resource prefix, action names) mean "load this reference".
  An uncovered cloud is reported as not covered; AWS rules are never applied to it.
- **Full, product-first names** (`terraform-plan-review`, `gitlab-repo`), lowercase
  kebab case, matching the folder and the `name:` field, as the Agent Skills spec
  requires. Platform pairs are symmetric: `github-repo` with `github-actions`,
  `gitlab-repo` with `gitlab-ci`.
- **Each skill folder is self-contained.** Skills are installed one folder at a time
  (`npx skills add --skill`), so a link may not leave the folder. Shared docs are copied
  into `references/` by `scripts/generate.sh`, and `check-skills.sh` fails on `../`
  links.
- **Evals per cloud.** A new reference ships with at least one bad and one clean
  fixture in the skill's existing `evals/cases/`.

## Consequences

- Adding a cloud is a reference file plus fixtures, not a new skill, so trigger
  descriptions, overlap rules and waivers stay as they are.
- SKILL.md bodies stay AWS-first for now. Moving AWS detail into `references/aws.md`
  would make the bodies cloud-neutral; it is deferred until a third cloud lands, when
  the shape of the shared part is clearer.
- Renaming the skills was a breaking change (2.0.0). Rule IDs did not change.

## Public repository rule

This repository is public. Skills, fixtures, ADRs, commit messages, pull requests and
issues must not contain customer or employer names, account or subscription IDs, real
resource names, internal hostnames or people's names. Fixtures use `acme` and
`example-org`. The pull request template carries the check.
