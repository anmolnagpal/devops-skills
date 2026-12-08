# terraform-az-modules conventions

Read this for modules in the [terraform-az-modules](https://github.com/terraform-az-modules)
layout: repos named `terraform-azurerm-<service>`, published as
`terraform-az-modules/<service>/azurerm`. These conventions are in addition to the core
rules in SKILL.md; the rule IDs are the same.

## Labels and naming

Every module calls the shared tags module first and uses it for names and tags:

```hcl
module "labels" {
  source          = "terraform-az-modules/tags/azurerm"
  version         = "1.0.2"   # check the registry for the latest before pinning
  name            = var.custom_name == null ? var.name : var.custom_name
  location        = var.location
  environment     = var.environment
  managedby       = var.managedby
  label_order     = var.label_order
  repository      = var.repository
  deployment_mode = var.deployment_mode
  extra_tags      = var.extra_tags
}
```

- Every resource sets `tags = module.labels.tags`.
- Names: `local.name = var.custom_name != null ? var.custom_name : module.labels.id`, and
  each resource formats it with its type keyword. `resource_position_prefix` (default
  `true`) puts the keyword first: `format("st-%s", local.name)`, else
  `format("%s-st", local.name)`.
- Calling a module inside a module is the one place an exact `version` is right: the
  labels module is part of this module's behaviour.

## Standard variables

Every module carries, in a `## Labels` section of `variables.tf`: `name`, `environment`,
`location`, `resource_group_name`, `label_order` (default
`["name", "environment", "location"]`), `managedby` (default `"terraform-az-modules"`),
`repository`, `deployment_mode`, `extra_tags`, `custom_name`, `resource_position_prefix`,
and `enabled`.

**TFMOD-DOC-001:** `repository` must default to this repo's URL,
`https://github.com/terraform-az-modules/terraform-azurerm-<service>`. A copied default
that names another repo (or an old `terraform-azure-<service>` name) is a finding.

## Versions

- `required_version = ">= 1.10.0"` is the org floor (needed for the test framework
  features in use).
- `azurerm` declared with a floor (`>= 4.0`). With azurerm 5 current, TFMOD-VER-003 applies
  until an example or test has run on 5.x; then either set `>= 4.0, < 6.0` or raise
  the floor.

## Secure defaults to check (TFMOD-SAFE-001)

| Resource | Default should be |
|---|---|
| Storage account | `public_network_access_enabled = false`, `allow_nested_items_to_be_public = false`, `min_tls_version = "TLS1_2"`, `https_traffic_only_enabled = true`, `shared_access_key_enabled = false` where callers can use Entra ID |
| Key Vault | `public_network_access_enabled = false`, `purge_protection_enabled = true`, RBAC authorization on |
| PostgreSQL / MySQL Flexible, SQL, Redis, ACR, Cognitive | public network access off; private endpoint inputs available |
| AKS | `local_account_disabled = true`, OIDC issuer and workload identity on, private cluster or authorized IP ranges |
| Any data resource | diagnostic settings available (`enable_diagnostic`, `log_analytics_workspace_id`) |

Private endpoints follow one pattern across the org: `enable_private_endpoint`,
`subnet_id`, `private_dns_zone_ids`.

## Examples and tests

- `examples/basic/` (required inputs only), `examples/complete/`, and one per feature
  (`private_endpoint/`, `cmk_enable/`, ...). Each example calls the resource-group module
  from the registry and this module with `source = "../.."`, and configures
  `provider "azurerm" { features {} }`.
- `tests/` or `tests/unit/` with `mock_provider "azurerm"`; see
  `terraform-azurerm-key-vault` for the reference shape (secure defaults asserted, mocked
  `azurerm_client_config`). A `run` with `command = plan` and no mock provider needs
  Azure credentials in CI: TFMOD-TEST-001.

## Repository files

- `README.yaml` is the source; `README.md` is generated from it and terraform-docs.
- `.releaserc.json` with conventional commits; `CHANGELOG.md` written by the release.
- `.pre-commit-config.yaml`: `terraform_fmt`, `terraform_docs`, `terraform_tflint`
  (documented and typed variables, pinned module sources, standard structure),
  `terraform_validate`.
- Workflows call `clouddrove/github-shared-workflows` reusable workflows: one
  `smurf-tf-checks` job per example, `tf-lint`, `checkov`, `tag-release` on merge. Review
  the pinning of those calls with `/clouddrove:github-actions`.
