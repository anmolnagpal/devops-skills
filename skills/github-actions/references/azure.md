# GitHub Actions to Azure

Read this when a workflow uses `azure/login`, `azure/*` actions, `az` commands, or
`ARM_*` environment variables for Terraform.

## Authentication (SEC-IAM-002, CICD-SEC-001)

Use OIDC (workload identity federation). No client secret is stored anywhere.

Flag:
- `SEC-IAM-002`: `creds: ${{ secrets.AZURE_CREDENTIALS }}` (a JSON blob with a client secret),
  or `ARM_CLIENT_SECRET` from a secret. A long-lived credential stored for CI.
- `CICD-SEC-001`: the same values written into the workflow file itself.
- A secret in job-level `env:`: every step in the job, including third-party actions, can read
  it. Scope it to the steps that need it.
- One identity for plan and apply. Plans run on pull requests, so give the plan identity
  `Reader` (plus state access) and the apply identity write access, federated only for the
  protected environment.

Federated credential subjects (on the app registration or user-assigned identity):

| Use | `subject` |
|---|---|
| Plan on pull requests | `repo:<org>/<repo>:pull_request` |
| Apply from main | `repo:<org>/<repo>:ref:refs/heads/main` |
| Apply through an environment (preferred) | `repo:<org>/<repo>:environment:<name>` |

Workflow shape:

```yaml
permissions:
  id-token: write
  contents: read

jobs:
  apply:
    environment: production        # required reviewers set on the environment
    runs-on: ubuntu-latest
    env:
      ARM_USE_OIDC: "true"
      ARM_CLIENT_ID: ${{ vars.AZURE_CLIENT_ID }}
      ARM_TENANT_ID: ${{ vars.AZURE_TENANT_ID }}
      ARM_SUBSCRIPTION_ID: ${{ vars.AZURE_SUBSCRIPTION_ID }}
    steps:
      - uses: actions/checkout@<sha>  # pin to the full commit SHA of the latest release
      - uses: azure/login@<sha>
        with:
          client-id: ${{ vars.AZURE_CLIENT_ID }}
          tenant-id: ${{ vars.AZURE_TENANT_ID }}
          subscription-id: ${{ vars.AZURE_SUBSCRIPTION_ID }}
```

Client, tenant and subscription IDs are identifiers, not secrets; repository or environment
variables are fine.

## Production gate (CICD-FLOW-002)

An apply that reaches production must run in a GitHub `environment:` with required reviewers.
An issue-based approval step with a short timeout is not a substitute: it is not enforced by
GitHub and expires before anyone reads the plan. Bind the apply to the reviewed plan (upload
the plan as an artifact and apply that file).

## Pinning (CICD-PIN-001)

`azure/login`, `hashicorp/setup-terraform`, scanners and any reusable workflow called with
`uses:` must be pinned to a full commit SHA. `@master` or `@main` in a job that holds Azure
credentials is a blocking finding. Do not install tools by piping a downloaded script into a shell in such a job;
bake them into the runner image or use a pinned setup action.
