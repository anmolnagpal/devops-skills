# Google Cloud cost checks

Read this when the code or the project is Google Cloud. Same `COST-*` IDs as the catalog. The
diagnostic scripts in `scripts/` are AWS-only; for Google Cloud, review the Terraform and use the
queries below.

## Compute

| ID | On Google Cloud |
|---|---|
| COST-COMP-001 | Machine types far above observed use, or a predefined type where a custom machine type fits; check the machine type recommender. |
| COST-COMP-002 | A managed instance group with no `google_compute_autoscaler`, or a GKE node pool with no autoscaling. |
| COST-COMP-003 | Non-production VMs running all the time with no instance schedule (`google_compute_resource_policy` with `instance_schedule_policy`). |
| COST-COMP-004 | x86 machine types where an Arm series (Tau T2A, C4A) runs the same workload for less. |

Steady workloads with no committed use discount are worth raising too, as an advisory note
without a rule ID. Spot VMs for batch and fault-tolerant work belong here too.

## Storage

| ID | On Google Cloud |
|---|---|
| COST-STOR-001 | Buckets with no `lifecycle_rule` moving or deleting cold objects (Nearline, Coldline, Archive), and no Autoclass. |
| COST-STOR-002 | Persistent disks attached to nothing, old snapshots and unused custom images. |
| COST-STOR-003 | `pd-ssd` where `pd-balanced` (or Hyperdisk sized to need) gives the IOPS required. |

Multi-region or dual-region buckets for non-production or easily rebuilt data belong under
COST-STOR-001.

## Database

| ID | On Google Cloud |
|---|---|
| COST-DB-001 | Cloud SQL with `availability_type = "REGIONAL"` (HA) on non-production; tiers far above use. |

COST-DB-002 is Aurora-specific and has no Google Cloud equivalent.

## Network

| ID | On Google Cloud |
|---|---|
| COST-NET-001 | Several Cloud NAT gateways where one per region serves; traffic to Google APIs going through NAT instead of Private Google Access on the subnet. |
| COST-NET-002 | Reserved static external IPs not attached to anything (billed while unused). |

## Labels

COST-TAG-001: no `cost-center`, `owner`, `environment` labels. The billing export to BigQuery
groups cost by labels; set them with the provider's `default_labels`.

## Read-only queries

```bash
# Disks attached to nothing
gcloud compute disks list --project <project> --filter="-users:*" --format="table(name,zone,sizeGb,type)"
# Static IPs reserved but not in use
gcloud compute addresses list --project <project> --filter="status=RESERVED" --format="table(name,region,address)"
# Machine type recommendations for one zone
gcloud recommender recommendations list --project <project> --location <zone> \
  --recommender=google.compute.instance.MachineTypeRecommender
```

Pass `--project` on every command: the active gcloud project is global state and can change
between commands. Under a viewer role some recommender reads return empty rather than an error;
empty is not proof of zero.
