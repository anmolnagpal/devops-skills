# Trigger-phrase evals: gitlab-repo
The `description` in `SKILL.md` is the only text the model reads when deciding
whether to load this skill. These are the prompts that decision has to get right.

Tier-1 (`scripts/check-prompts.sh`) checks this file is shaped usefully. Tier-2
actually runs it: `EVALS=1 bash scripts/run-behavioral-evals.sh --triggers gitlab-repo`.

## Should load

- "audit my gitlab project settings"
- "set up protected branches in gitlab"
- "configure merge request approval rules"
- "is secret push protection on for this project?"
- "cut a gitlab release"

## Should not load

- "review my .gitlab-ci.yml" → `gitlab-ci`, pipelines not project settings
- "set up branch protection on github" → `github-repo`
