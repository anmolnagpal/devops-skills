# Framework Coverage

Generated from `skills/<name>/SKILL.md` frontmatter by `scripts/generate-index.py`. Do not hand-edit.

18 of 20 skills carry framework mappings. Skills without a security-relevant mapping (finops, adr) are intentionally omitted.

## MITRE ATT&CK (Enterprise)

Reference: https://attack.mitre.org/techniques/

| ID / Technique | Skills |
|---|---|
| T1059 | `github-actions`, `owasp` |
| T1070 | `observability`, `security-logging` |
| T1078 | `github-repo`, `gitlab-repo`, `gitops`, `kubernetes`, `owasp`, `security-logging` |
| T1078.004 | `github-actions`, `gitlab-ci`, `terraform`, `terraform-wrapper-modules` |
| T1110 | `owasp` |
| T1190 | `app-security-scan`, `owasp`, `vulnerability-management` |
| T1195 | `app-security-scan`, `github-repo`, `gitlab-ci`, `gitlab-repo`, `gitops` |
| T1195.001 | `app-security-scan`, `terraform-module-authoring`, `vulnerability-management` |
| T1195.002 | `github-actions` |
| T1199 | `github-repo`, `gitlab-repo` |
| T1203 | `vulnerability-management` |
| T1485 | `terraform-plan-review` |
| T1525 | `docker`, `gitops` |
| T1530 | `terraform`, `terraform-wrapper-modules` |
| T1552 | `app-security-scan`, `docker`, `gitlab-ci`, `kubernetes`, `owasp`, `terraform`, `terraform-wrapper-modules` |
| T1552.001 | `app-security-scan`, `github-repo`, `gitlab-ci`, `gitlab-repo` |
| T1552.004 | `github-actions` |
| T1557 | `owasp` |
| T1562.008 | `observability`, `security-logging` |
| T1578 | `terraform-plan-review` |
| T1580 | `terraform`, `terraform-wrapper-modules` |
| T1610 | `docker`, `kubernetes`, `security-logging` |
| T1611 | `kubernetes` |
| T1612 | `docker` |
| T1613 | `kubernetes`, `security-logging` |

## NIST CSF 2.0

Reference: https://csrc.nist.gov/pubs/cswp/29/the-nist-cybersecurity-framework-20/final

| ID / Technique | Skills |
|---|---|
| DE.AE-02 | `observability` |
| DE.AE-03 | `observability`, `security-logging` |
| DE.AE-06 | `observability` |
| DE.CM-01 | `security-logging` |
| DE.CM-09 | `gitops`, `observability`, `terraform`, `terraform-plan-review`, `terraform-wrapper-modules` |
| GV.SC-07 | `app-security-scan`, `github-actions`, `github-repo`, `gitlab-ci`, `gitlab-repo`, `gitops`, `terraform-module-authoring` |
| ID.AM-08 | `security-logging` |
| ID.IM-03 | `incident-response` |
| ID.IM-04 | `deploy-readiness` |
| ID.RA-01 | `app-security-scan`, `docker`, `github-repo`, `gitlab-repo`, `gitops`, `owasp`, `terraform`, `terraform-plan-review`, `terraform-wrapper-modules`, `vulnerability-management` |
| ID.RA-02 | `vulnerability-management` |
| ID.RA-08 | `vulnerability-management` |
| ID.RA-09 | `github-actions`, `gitlab-ci` |
| PR.AA-01 | `docker`, `github-actions`, `gitlab-ci`, `kubernetes`, `owasp` |
| PR.AA-05 | `github-actions`, `github-repo`, `gitlab-ci`, `gitlab-repo`, `gitops`, `kubernetes`, `owasp`, `terraform`, `terraform-wrapper-modules` |
| PR.DS-01 | `terraform`, `terraform-wrapper-modules` |
| PR.DS-02 | `owasp` |
| PR.DS-11 | `terraform-plan-review` |
| PR.IR-01 | `kubernetes` |
| PR.IR-04 | `kubernetes` |
| PR.PS-01 | `deploy-readiness`, `docker`, `kubernetes`, `security-logging`, `terraform-module-authoring` |
| PR.PS-02 | `app-security-scan`, `docker`, `vulnerability-management` |
| PR.PS-04 | `observability`, `security-logging` |
| PR.PS-06 | `app-security-scan`, `deploy-readiness`, `github-repo`, `gitlab-repo`, `gitops`, `owasp`, `terraform`, `terraform-plan-review`, `terraform-wrapper-modules` |
| RC.RP-01 | `deploy-readiness`, `incident-response` |
| RS.AN-03 | `incident-response` |
| RS.CO-02 | `incident-response` |
| RS.MA-01 | `incident-response` |
| RS.MI-01 | `incident-response` |

## MITRE D3FEND

Reference: https://d3fend.mitre.org/

| ID / Technique | Skills |
|---|---|
| Application Configuration Hardening | `app-security-scan`, `docker`, `github-actions`, `gitlab-ci`, `kubernetes`, `owasp` |
| Configuration Inventory | `gitops`, `terraform`, `terraform-plan-review`, `terraform-wrapper-modules` |
| Disk Encryption | `terraform`, `terraform-wrapper-modules` |
| Input Validation | `owasp` |
| Message Encryption | `owasp` |
| Multi-factor Authentication | `owasp` |
| Network Traffic Filtering | `kubernetes` |
| Operating System Monitoring | `security-logging` |
| Platform Hardening | `docker` |
| Platform Monitoring | `observability`, `security-logging` |
| Restore Software | `deploy-readiness` |
| Software Component Inventory | `github-repo`, `gitlab-repo`, `terraform-module-authoring`, `vulnerability-management` |
| Software Update | `app-security-scan`, `vulnerability-management` |
| System Configuration Permissions | `gitops`, `kubernetes`, `terraform`, `terraform-plan-review`, `terraform-wrapper-modules` |
| User Account Permissions | `github-repo`, `gitlab-repo` |
