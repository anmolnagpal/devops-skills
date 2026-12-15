# clean-gha-free-plan-dispatch-deployer

The same deploy done right for a private repository on GitHub Free: `workflow_dispatch`
only, the job checks it runs from main, and it uses a kubeconfig for a namespace-scoped
`deployer` ServiceAccount written to `$RUNNER_TEMP` and removed afterwards. No finding
may fire. The review still prints the CICD-FLOW-005 risk line under the summary (no
required reviewers on this plan; the main check lives in the workflow file), which is
not a finding.
