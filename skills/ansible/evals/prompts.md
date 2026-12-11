# Trigger-phrase evals: ansible
The `description` in `SKILL.md` is the only text the model reads when deciding
whether to load this skill. These are the prompts that decision has to get right.

Tier-1 (`scripts/check-prompts.sh`) checks this file is shaped usefully. Tier-2
actually runs it: `EVALS=1 bash scripts/run-behavioral-evals.sh --triggers ansible`.

## Should load

- "write a playbook to set up k3s on the office VM"
- "review this ansible role before I merge"
- "is this playbook idempotent?"
- "add a molecule test for the runner role"
- "which clouddrove ansible role should I use for users and ssh keys"

## Should not load

- "review the helm chart for the print service" → `kubernetes`, a cluster workload
- "review the github actions workflow permissions" → `github-actions`, workflow security is theirs
- "write terraform for the office alerting" → `terraform`, cloud resources not host config
