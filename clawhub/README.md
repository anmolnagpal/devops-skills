# ClawHub listings

Source files for the skills published at [clawhub.ai/anmolnagpal](https://clawhub.ai/anmolnagpal). They came from `anmolnagpal/cloud-skills`.

They are separate from the `devops-skills` plugin. They have no rule IDs or evals, and `scripts/generate.sh` ignores them. New work belongs in `skills/`.

ClawHub publishes every skill under MIT-0, so the files in this folder are MIT-0 too. Do not publish anything from `skills/` there.

## Publish a change

1. Edit `clawhub/<folder>/SKILL.md` and raise its `version`. Merge the change here first.
2. Open `https://clawhub.ai/skills/publish?updateSlug=<folder>&ownerHandle=anmolnagpal` and upload the file.
3. Wait for the security scan, check that the listing says "Clean". It usually takes a few minutes.

If a skill asks people to paste data, tell them what to mask first. The scan flags skills that do not.

## Skills

| Folder | Listing title |
|---|---|
| [`activity-log-detector`](activity-log-detector/SKILL.md) | azure-activity-log-detector |
| [`anomaly-explainer`](anomaly-explainer/SKILL.md) | aws-anomaly-explainer |
| [`bandwidth-optimizer`](bandwidth-optimizer/SKILL.md) | azure-bandwidth-optimizer |
| [`bigquery-optimizer`](bigquery-optimizer/SKILL.md) | gcp-bigquery-optimizer |
| [`cloudtrail-threat-detector`](cloudtrail-threat-detector/SKILL.md) | aws-cloudtrail-threat-detector |
| [`compliance-analyzer`](compliance-analyzer/SKILL.md) | aws-compliance-analyzer |
| [`cud-advisor`](cud-advisor/SKILL.md) | gcp-cud-advisor |
| [`data-transfer-optimizer`](data-transfer-optimizer/SKILL.md) | aws-data-transfer-optimizer |
| [`defender-posture-reviewer`](defender-posture-reviewer/SKILL.md) | azure-defender-posture-reviewer |
| [`devtest-optimizer`](devtest-optimizer/SKILL.md) | azure-devtest-optimizer |
| [`entra-id-auditor`](entra-id-auditor/SKILL.md) | azure-entra-id-auditor |
| [`finops-report`](finops-report/SKILL.md) | aws-finops-report |
| [`guardduty-explainer`](guardduty-explainer/SKILL.md) | aws-guardduty-explainer |
| [`iam-policy-auditor`](iam-policy-auditor/SKILL.md) | aws-iam-policy-auditor |
| [`idle-resource-detector`](idle-resource-detector/SKILL.md) | aws-idle-resource-detector |
| [`key-vault-auditor`](key-vault-auditor/SKILL.md) | azure-key-vault-auditor |
| [`networking-optimizer`](networking-optimizer/SKILL.md) | gcp-networking-optimizer |
| [`nsg-firewall-auditor`](nsg-firewall-auditor/SKILL.md) | azure-nsg-firewall-auditor |
| [`reservations-hybrid-advisor`](reservations-hybrid-advisor/SKILL.md) | azure-reservations-hybrid-advisor |
| [`ri-savings-advisor`](ri-savings-advisor/SKILL.md) | aws-ri-savings-advisor |
| [`s3-exposure-auditor`](s3-exposure-auditor/SKILL.md) | aws-s3-exposure-auditor |
| [`secrets-scanner`](secrets-scanner/SKILL.md) | aws-secrets-scanner |
| [`security-group-auditor`](security-group-auditor/SKILL.md) | aws-security-group-auditor |
| [`spend-analyzer`](spend-analyzer/SKILL.md) | aws-spend-analyzer |
| [`spot-strategy`](spot-strategy/SKILL.md) | aws-spot-strategy |
| [`spot-vm-strategy`](spot-vm-strategy/SKILL.md) | gcp-spot-vm-strategy |
| [`storage-exposure-auditor`](storage-exposure-auditor/SKILL.md) | azure-storage-exposure-auditor |
| [`tagging-auditor`](tagging-auditor/SKILL.md) | aws-tagging-auditor |
| [`terraform-reviewer`](terraform-reviewer/SKILL.md) | aws-terraform-security-reviewer |
