# Trigger-phrase evals: terraform-module-authoring
The `description` in `SKILL.md` is the only text the model reads when deciding
whether to load this skill. These are the prompts that decision has to get right.

Tier-1 (`scripts/check-prompts.sh`) checks this file is shaped usefully. Tier-2
actually runs it: `EVALS=1 bash scripts/run-behavioral-evals.sh --triggers terraform-module-authoring`.

## Should load

- "create a new terraform module for azure redis"
- "review this module PR before we release it"
- "write terraform tests for this module"
- "bump azurerm to v5 in this module"
- "is this module ready to release?"

## Should not load

- "review the terraform in our prod environment" → `terraform`, a root configuration
- "is this plan safe to apply?" → `terraform-plan-review`
