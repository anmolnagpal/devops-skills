# DevOps Skills

16 skills that review infrastructure code and pipelines in Claude. Each review skill reports findings with a stable rule ID, the exact file and line, and a fix. Findings are split into blocking (fix before merging or deploying) and advisory, so the same problem is reported the same way every time.

## Try it

- "Review this Terraform plan before I apply it."
- "Check these Kubernetes manifests for security problems."
- "Review my GitHub Actions workflows."

## Skills

| Skill | What it covers |
|---|---|
| `adr` | Capture architectural decisions that have already been made, as structured ADRs (Architecture Decision Records) |
| `ansible` | Write and review Ansible for servers outside Kubernetes |
| `app-security-scan` | Application-level security review |
| `deploy-readiness` | Deployment strategy, production-readiness gating, and rollback planning for AWS/EKS services |
| `docker` | Docker operations, Dockerfile best practices, Compose, image optimization, and registry workflows |
| `github-actions` | GitHub Actions workflow review, scaffolding, and security hardening |
| `gitlab-ci` | GitLab CI/CD pipeline review and scaffolding for Terraform and Helm/EKS deployments, including individual stages, jobs, manual gates on prod stages, and pipeline credentials |
| `gitops` | Argo CD and Flux review and scaffolding |
| `incident-response` | Runbooks, on-call readiness, incident response, and blameless postmortems |
| `kubernetes` | Kubernetes and Helm review and scaffolding for EKS, AKS, GKE and DOKS workloads, and for self-managed clusters such as k3s |
| `observability` | Observability review and scaffolding |
| `owasp` | Security review requiring judgment about exploitability |
| `security-logging` | Review whether security-relevant logging is enabled, complete, shipped off-host, and tamper-resistant across Kubernetes and the cloud control plane |
| `terraform` | Terraform review, scaffolding, and version upgrades for AWS (terraform-aws-modules), Azure (azurerm), Google Cloud (google) and DigitalOcean (digitalocean) |
| `terraform-plan-review` | Review a Terraform plan before applying it |
| `vulnerability-management` | CVE triage and vulnerability management |

## What it runs, sends and stores

This edition is Markdown instructions only. It has no hooks, scripts or MCP servers, collects no data, and contacts no service of its own. The skills pre-approve reading files and nothing else. Some suggest a scanner or a read-only cloud command, and Claude asks you before it runs one.

## Full plugin

The [full version](https://github.com/anmolnagpal/devops-skills) adds 5 more skills (finops, github-repo, gitlab-repo, terraform-module, terraform-wrapper), a safety hook that blocks destructive commands, automatic activation by file type, and Cursor and Codex support. Report issues there.

MIT licensed.
