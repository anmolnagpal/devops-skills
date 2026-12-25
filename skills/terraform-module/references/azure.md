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
- `azurerm` declared with a proven floor: the lowest version the module validates on
  (`>= 4.0` is the org minimum, many modules need more). TFMOD-VER-003 does not apply
  when an org job runs every module on the newest azurerm (`init -upgrade` plus
  `validate`); without one, it applies until an example or test has run on the current
  major.

## Secure defaults to check (TFMOD-SAFE-001)

| Resource | Default should be |
|---|---|
| Storage account | `public_network_access_enabled = false`, `allow_nested_items_to_be_public = false`, `min_tls_version = "TLS1_2"`, `https_traffic_only_enabled = true`, `shared_access_key_enabled = false` where callers can use Entra ID |
| Key Vault | `public_network_access_enabled = false`, `purge_protection_enabled = true`, RBAC authorization on |
| PostgreSQL / MySQL Flexible, SQL, Redis, ACR, Cognitive | public network access off; private endpoint inputs available |
| AKS | `local_account_disabled = true`, OIDC issuer and workload identity on, private cluster or authorized IP ranges |
| Any data resource | diagnostic settings available (the `diagnostic_settings` interface below) |

## Interfaces (target shape)

New variables follow the Azure Verified Modules interface shapes, kept on azurerm. Every
map, set or object variable has `nullable = false` and typed `optional()` attributes.

| Variable | Shape | Default |
|---|---|---|
| `private_endpoints` | map of objects: `subnet_resource_id`, `private_dns_zone_resource_ids` (set), optional name, IPs, tags; plus `private_endpoints_manage_dns_zone_group` (bool) | `{}`, and `true` |
| `diagnostic_settings` | map of objects: `log_categories`, `log_groups`, `metric_categories` (sets) and any of `workspace_resource_id`, `storage_account_resource_id`, `event_hub_authorization_rule_resource_id` | `{}` |
| `lock` | `object({ kind = string, name = optional(string) })`, `kind` validated to `CanNotDelete` or `ReadOnly` | `null` |
| `role_assignments` | map of objects: `role_definition_id_or_name`, `principal_id`, optional `description`, `condition`, `condition_version`, `principal_type`, `skip_service_principal_aad_check` (default `false`) | `{}` |
| `managed_identities` | `object({ system_assigned = optional(bool, false), user_assigned_resource_ids = optional(set(string), []) })` | `{}` |
| `customer_managed_key` | object with key vault and key references, where the service supports CMK | `null` |

Outputs: `resource_id`, `name` and `resource` (the whole primary object, `sensitive = true`
if it carries secrets), each wrapped so it survives `enabled = false`. A single resource
does not get a `[*]` list output.

Most modules today still use single-instance flags: `enable_private_endpoint` with one
`subnet_id` and `private_dns_zone_ids`, `enable_diagnostic` with one
`log_analytics_workspace_id`, `identity_type`. Those are the migration path, not the
pattern to copy into new code:

- Adding an interface is a minor release: the new variable goes next to the old flags,
  which keep working and are marked deprecated (description "Deprecated: use X", often in
  `deprecated_variables.tf`).
- Removing the old flags is a separate major release with a migration note.
- In a review, a new feature built on a legacy flag is TFMOD-DOC-001 advisory with the
  interface to use; a module that still has the old flags is not a finding by itself.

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
- Releases are label driven: `tag-release.yml` calls `release-tag.yml@v2` on merge, and
  the PR label `major`, `minor` or `patch` picks the version. No label, no release
  (TFMOD-REL-001). `CHANGELOG.md` is written by the release.
- `.pre-commit-config.yaml`: `terraform_fmt`, `terraform_docs`, `terraform_tflint`
  (documented and typed variables, pinned module sources, standard structure),
  `terraform_validate`.
- Workflows call `clouddrove/github-shared-workflows` reusable workflows: one
  `smurf-tf-checks` job per example, `tf-lint`, `checkov`, `tag-release` on merge. Review
  the pinning of those calls with `/devops-skills:github-actions`.
