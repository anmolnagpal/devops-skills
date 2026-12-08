# Azure (azurerm) plan checks

Read this when the plan's `resource_changes` contain `azurerm_*` or `azuread_*` types. Same
rule IDs as the catalog; this file lists what is data-bearing, what forces replacement, and
which diffs never settle on Azure.

## Data-bearing resources (TF-PLAN-001)

A `delete` or `["delete","create"]` on any of these loses data or breaks consumers:

- `azurerm_storage_account`, `azurerm_storage_container`, `azurerm_storage_share`,
  `azurerm_storage_blob`
- `azurerm_storage_container_immutability_policy` (a locked policy means the container
  cannot be deleted early; the plan may still show the attempt)
- `azurerm_key_vault`, `azurerm_key_vault_key` (encrypted data becomes unreadable),
  `azurerm_key_vault_secret`
- `azurerm_postgresql_flexible_server`, `azurerm_mysql_flexible_server`,
  `azurerm_mssql_server`, `azurerm_mssql_database`, `azurerm_cosmosdb_account`
- `azurerm_redis_cache`, `azurerm_kubernetes_cluster`, `azurerm_container_registry`
- `azurerm_log_analytics_workspace` (retained logs)
- `azurerm_user_assigned_identity` (a new identity has a new principal ID, so every role
  assignment and federated credential that pointed at the old one stops working)

A destroy of resources "not in configuration" usually means the code no longer matches what
is deployed (a resource was renamed, moved into a module, or applied from another branch).
Ask for the reconciling change (`moved` block, `terraform import`, or restoring the code)
before the apply; do not accept it as cleanup.

## Common force-new arguments

Changing these replaces the resource:

| Resource | Arguments |
|---|---|
| `azurerm_storage_account` | `name`, `account_kind` (some transitions), `account_tier`, `location` |
| `azurerm_kubernetes_cluster` | `name`, `location`, `dns_prefix`, `default_node_pool.vm_size` (without a temporary pool), `network_profile.network_plugin` |
| `azurerm_postgresql_flexible_server` | `name`, `location`, `administrator_login`, `delegated_subnet_id`, `private_dns_zone_id` |
| `azurerm_key_vault` | `name`, `location`, `tenant_id` |
| `azurerm_subnet` | `name`, `virtual_network_name` |
| `azurerm_user_assigned_identity` | `name`, `location`, `resource_group_name` |
| any resource | `resource_group_name`, `location` |

## Diffs that never settle (TF-PLAN-003)

- `azurerm_monitor_diagnostic_setting` with `enabled_metric { category = "AllMetrics" }`:
  Azure stores the expanded categories, so every plan shows a change. Declare the categories
  explicitly.
- Tags set by Azure Policy (or by the portal) that the code does not declare. Add them to the
  code or `ignore_changes` with a reason.
- AKS `kubernetes_version` or node image upgrades applied by auto-upgrade channels. Use
  `ignore_changes` on the auto-managed field or turn the channel off.

## Secrets in plan output (TF-PLAN-002)

Plan JSON can carry `primary_access_key`, `primary_connection_string`,
`administrator_password`, `kube_config_raw` and `client_secret` values. Report the address and
attribute path, never the value.
