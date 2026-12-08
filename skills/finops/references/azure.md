# Azure cost checks

Read this when the code or the account is Azure. Same `COST-*` IDs as the catalog. The
diagnostic scripts in `scripts/` are AWS-only; for Azure, review the Terraform and use the
queries below.

## Compute

| ID | On Azure |
|---|---|
| COST-COMP-001 | VM or node pool size far above observed use (D16s, E-series) without a reason in code. |
| COST-COMP-002 | VM Scale Set or AKS user pool with no autoscale (`azurerm_monitor_autoscale_setting`, cluster autoscaler). |
| COST-COMP-003 | Non-production VMs running all the time: no `azurerm_dev_test_global_vm_shutdown_schedule`, no Dev/Test subscription pricing. |
| COST-COMP-004 | x86 VMs or node pools where an Arm size (Ampere based, for example Dpsv5 or Epsv5) runs the same workload for less. |

Steady workloads with no Reservation or Savings Plan coverage are worth raising too, as an advisory note without a rule ID.

## Storage

| ID | On Azure |
|---|---|
| COST-STOR-001 | No `azurerm_storage_management_policy` moving cold blobs to Cool, Cold or Archive; Premium disks or storage where Standard fits. |
| COST-STOR-002 | Unattached managed disks and old snapshots. |
| COST-STOR-003 | Premium SSD (v1) managed disks where Premium SSD v2 or Standard SSD gives the needed IOPS for less. |

Geo-redundant replication (GRS, RA-GRS, GZRS) on non-production or easily rebuilt data is the same kind of waste; note it under COST-STOR-001.

## Database

| ID | On Azure |
|---|---|
| COST-DB-001 | Zone-redundant HA or geo-redundant backup on non-production servers; provisioned tiers where serverless or Burstable fits. |

COST-DB-002 is Aurora-specific and has no Azure equivalent.

## Network

| ID | On Azure |
|---|---|
| COST-NET-001 | Several NAT gateways or VPN gateways where one serves; Application Gateway or Front Door premium tiers for internal traffic. |
| COST-NET-002 | Idle public IPs (Standard SKU is billed while unattached), unused load balancers and gateways. |

## Tags

COST-TAG-001: no `cost-center`, `owner`, `environment` tags. Azure cost analysis groups by
tag, and resources do not inherit tags from their resource group.

## Read-only queries

```bash
# Unattached managed disks
az disk list --query "[?managedBy==null].{name:name, rg:resourceGroup, sizeGb:diskSizeGb, sku:sku.name}" -o table
# Public IPs not attached to anything
az network public-ip list --query "[?ipConfiguration==null].{name:name, rg:resourceGroup, sku:sku.name}" -o table
# Advisor cost recommendations
az advisor recommendation list --category Cost -o table
```

Pass `--subscription <id>` on every command when more than one subscription is in scope: the
CLI's active subscription is global state and can change between commands. Under a Reader role
some cost and reservation reads return empty rather than an error; empty is not proof of zero.
