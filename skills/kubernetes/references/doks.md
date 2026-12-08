# DOKS (DigitalOcean Kubernetes)

Read this when the cluster is DOKS: `doks.digitalocean.com/*` node labels,
`service.beta.kubernetes.io/do-loadbalancer-*` annotations, or Terraform declaring
`digitalocean_kubernetes_cluster`. The Helm and workload rules in the main skill apply
unchanged; this file replaces the EKS-specific parts.

## DigitalOcean access from pods (SEC-IAM-002)

DOKS has no workload identity: a pod that calls the DigitalOcean API or Spaces needs a token or
Spaces key. Keep that blast radius small:

- a custom-scoped token or a bucket-scoped Spaces key, one per workload, with an expiry;
- delivered through External Secrets (or the platform's secret store), never in values or a
  committed Secret;
- flag a full-access token mounted in a workload, or one token shared by unrelated workloads.

## Secrets (SEC-SEC-001)

Same as any cluster: no committed Secret manifests with real values; External Secrets or Sealed
Secrets for anything in Git.

## Cluster settings to check in Terraform

| Setting | Expect |
|---|---|
| `vpc_uuid` | a dedicated VPC per environment |
| `control_plane_firewall` | `enabled = true` with `allowed_addresses` limited to known ranges; otherwise the API server is open to the internet (with auth) |
| `ha` | `true` for production (cannot be turned off once on) |
| `auto_upgrade` with `maintenance_policy` | on, with a window that suits the team |
| `surge_upgrade` | `true` (the default), so upgrades do not drain capacity |
| `registry_integration` | `true` when pulling from DigitalOcean Container Registry, instead of image pull secrets in Git |
| node pools | `auto_scale = true` with `min_nodes` / `max_nodes` on workload pools |

## Load balancers

Each `Service` of type `LoadBalancer` creates a billed DigitalOcean load balancer. Expect:

- `service.beta.kubernetes.io/do-loadbalancer-protocol: "https"` (or TLS passthrough) with a
  certificate, and `do-loadbalancer-redirect-http-to-https: "true"`;
- one ingress controller behind one load balancer rather than a load balancer per service
  (cost, COST-NET-001).

## Cost (COST-K8S-001, COST-K8S-003)

Requests and limits apply as written. DigitalOcean has no spot capacity, so COST-K8S-002 does
not apply; say so instead of reporting it.
