# DigitalOcean cost checks

Read this when the code or the account is DigitalOcean. Same `COST-*` IDs as the catalog. The
diagnostic scripts in `scripts/` are AWS-only; for DigitalOcean, review the Terraform and use the
queries below.

## Compute

| ID | On DigitalOcean |
|---|---|
| COST-COMP-001 | Droplet sizes far above observed use (check the monitoring graphs or the agent's metrics). |
| COST-COMP-002 | Fixed Droplet counts behind a load balancer where a `digitalocean_droplet_autoscale` pool fits; DOKS node pools without `auto_scale`. |
| COST-COMP-003 | Non-production Droplets kept around all the time. **A powered-off Droplet is still billed**: the fix is snapshot and destroy, or recreate from code when needed. |

COST-COMP-004 does not apply: DigitalOcean has no Arm Droplets. Say so rather than reporting it.

## Storage

| ID | On DigitalOcean |
|---|---|
| COST-STOR-001 | Spaces buckets with no `lifecycle_rule` expiring old objects or old versions. Spaces has one storage class, so the fix is expiry, not tiering. |
| COST-STOR-002 | Volumes attached to no Droplet, old volume and Droplet snapshots. |

COST-STOR-003 does not apply (one block storage type).

## Database

| ID | On DigitalOcean |
|---|---|
| COST-DB-001 | `node_count` above 1 (standby nodes) on non-production database clusters; read replicas nobody uses. |

## Network

| ID | On DigitalOcean |
|---|---|
| COST-NET-001 | A load balancer per service (each Kubernetes `LoadBalancer` Service creates one) where one ingress serves; several VPC NAT gateways where one serves. |
| COST-NET-002 | Reserved IPs not assigned to a Droplet (billed while unassigned). |

## Tags

COST-TAG-001: no `env:`, `owner:`, `cost-center:` tags, and resources not grouped into
`digitalocean_project`s. Tags are a list of strings on DigitalOcean.

## Read-only queries

```bash
# Volumes and the Droplets they are attached to (empty column means unattached)
doctl compute volume list --format ID,Name,Size,Region,DropletIDs
# Reserved IPs and their Droplet (empty means unassigned)
doctl compute reserved-ip list --format IP,Region,DropletID
# Snapshots by age
doctl compute snapshot list --format ID,Name,ResourceType,Size,CreatedAt
```

Use a read-only scoped token for these. Pass `--context` when more than one account is
configured: the active doctl context is global state.
