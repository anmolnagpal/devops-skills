# Trigger-phrase evals: terraform
The `description` in `SKILL.md` is the only text the model reads when deciding
whether to load this skill. These are the prompts that decision has to get right.

Tier-1 (`scripts/check-prompts.sh`) checks this file is shaped usefully. Tier-2
actually runs it: `EVALS=1 bash scripts/run-behavioral-evals.sh --triggers terraform`.

## Should load

- "review my terraform before I raise the MR"
- "check my .tf files"
- "review my infra" (in a repo of .tf files)
- "scaffold an RDS instance with encryption"
- "upgrade the aws provider, what breaks?"
- "is my backend configured properly?"

## Should not load

- "is this plan safe to apply?" → `terraform-plan-review`, the plan is a different artifact
- "review the modules under _modules/" → `terraform-wrapper-modules`, that is the wrapper pattern
