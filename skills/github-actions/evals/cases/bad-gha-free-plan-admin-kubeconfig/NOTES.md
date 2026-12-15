# bad-gha-free-plan-admin-kubeconfig

The header states the repository is private on GitHub Free, so required reviewers and
deployment branch policies cannot exist and CICD-FLOW-005 applies.

- `CICD-FLOW-005`: the production job runs on every push to main, with no human step
  at all, in a repository that cannot add one.
- `CICD-PERM-005`: the deploy step points `KUBECONFIG` at `/etc/rancher/k3s/k3s.yaml`,
  the k3s node's admin kubeconfig, so the job (and any workflow that reaches this
  runner) can change every namespace.

Must NOT fire: `CICD-FLOW-002` (replaced by CICD-FLOW-005 per exclusion 5),
`CICD-PIN-001` (SHA pins), `CICD-PERM-002` (baseline declared), `CICD-OPS-001` and
`CICD-OPS-002` (concurrency and timeouts set), `CICD-FLOW-001` (deploy needs test),
`CICD-SEC-004` (private repository), `CICD-SEC-003` (`github.sha` is not
attacker-controlled and goes through `env:`).
