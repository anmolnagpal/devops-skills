# Azure (azurerm) checks

Read this when the code declares `hashicorp/azurerm` or `hashicorp/azuread`. The rule
IDs are the same ones in the Rule Catalog; this file says what each one means on Azure.
The cloud-neutral rules (variables, outputs, descriptions, pinning, tags) apply
unchanged and are not repeated here.

## State

| ID | On Azure |
|---|---|
| TF-STATE-001 | No `backend "azurerm"` (storage account, container, key). Local state in a shared repo. |
| TF-STATE-002 | Locking is automatic (blob lease), so do not flag missing locking. Flag a state storage account that allows public network access or shared-key access without a reason, since the state holds connection strings and keys. |
| TF-STATE-003 | A `.tfstate` committed. On Azure it usually contains storage keys, SQL admin passwords and service principal secrets in plain text. |

One state file per root, keyed by root (`shared.tfstate`, `<env>-network.tfstate`), so a bad
apply in one environment cannot touch another's state.

## Providers and modules

| ID | On Azure |
|---|---|
| TF-PROV-001 | `azurerm`, `azuread`, `azapi` without `~>` pins. azurerm majors (3 to 4, 4 to 5) rename and remove arguments; an unpinned provider changes plans without a code change. |
| TF-PROV-002 | No `required_version` / `required_providers`. Also flag a `required_version` floor lower than what the modules in use require: `init` then fails with a confusing error on the declared minimum. |
| TF-MOD-002 | A module source on a branch (`?ref=main`, `?ref=feat/...`) or with no ref at all, including the `github.com/<org>/<repo>` form, which skips the registry and is easy to miss. Pin a registry `version` or a tag or commit SHA. |

Commit `.terraform.lock.hcl` for every root, generated for each platform that runs Terraform
(`terraform providers lock -platform=linux_amd64 -platform=darwin_arm64`). Without it each
`init` takes the newest provider in range, so a compromised or broken release reaches the next
plan with no code change.

## Secrets

| ID | On Azure |
|---|---|
| TF-VAR-001 | Hardcoded `client_secret`, storage `access_key`, `primary_connection_string`, `administrator_login_password`, or a private key (SSH, TLS, GitOps deploy key) in `.tf` or `.tfvars`, including base64-encoded values. A committed key must be **revoked and rotated**: deleting it from the file leaves it in git history. |
| TF-VAR-002 / TF-OUT-002 | Variables or outputs carrying those values without `sensitive = true`. |

Fix pattern: put the secret in Key Vault, read it with `data "azurerm_key_vault_secret"` or
pass it from the pipeline secret store, and mark the variable `sensitive = true`.

## Network exposure

| ID | On Azure |
|---|---|
| SEC-PUB-001 | Storage account with `allow_nested_items_to_be_public = true`, or a container with `container_access_type = "blob"` or `"container"`. |
| SEC-NET-003 | PaaS reachable from the internet: `public_network_access_enabled = true` on Storage, Key Vault, PostgreSQL / MySQL Flexible Server, Redis, ACR, Cognitive Services, with no `network_rules` / `network_acls` default `Deny`. Prefer private endpoints plus a private DNS zone. An NSG rule from `*`, `Internet` or `0.0.0.0/0` to 22 or 3389 is the same finding. |

Before reporting, read the root's `.tfvars`: many modules default to public access and the
tfvars turn it off. A scanner run without tfvars reports these as findings; check the values
the root actually passes.

## Identity

| ID | On Azure |
|---|---|
| SEC-IAM-001 | `azurerm_role_assignment` granting `Owner`, `Contributor` or `User Access Administrator` at subscription or management-group scope to a person or a broad group; a custom role with `actions = ["*"]`. Scope roles to the resource group or resource. |
| SEC-IAM-002 | Workloads or pipelines that call Azure with a long-lived client secret instead of a managed identity. Prefer `azurerm_user_assigned_identity` plus `azurerm_federated_identity_credential` (AKS workload identity, GitHub OIDC). |

## Data protection and logging

| ID | On Azure |
|---|---|
| TF-RES-002 | No `lifecycle { prevent_destroy = true }` on Key Vault, storage accounts holding data, databases. Key Vault also needs `purge_protection_enabled = true`. |
| SEC-LOG-001 | No `azurerm_monitor_diagnostic_setting` sending Key Vault, Storage, database and AKS control-plane logs to Log Analytics or storage. |
| SEC-LOG-002 | No `azurerm_network_watcher_flow_log` for NSGs carrying workload traffic. |
| SEC-LOG-004 | The container that keeps audit logs has no immutability policy (`azurerm_storage_container_immutability_policy`) or versioning, so the trail can be deleted. Once a policy is locked, the container cannot be removed early; treat any plan that replaces it as data loss. |

## Tags

TF-RES-001 applies as written. On Azure put the tags on the resource group and every
resource (`tags = local.common_tags`); resources do not inherit tags from their resource group.

## Scaffolding defaults

When asked to scaffold on Azure: `backend "azurerm"`; `azurerm` pinned `~>` to the current
major; `features {}` block present; `resource_group_name` and `location` as variables; private
endpoints instead of public access; managed identity instead of secrets; diagnostic settings on
every data resource; tags from `locals`. Check the provider and module registries for the
latest versions before pinning.
