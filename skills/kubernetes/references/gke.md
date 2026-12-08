# GKE (Google Kubernetes Engine)

Read this when the cluster is GKE: service accounts annotated `iam.gke.io/gcp-service-account`,
`cloud.google.com/*` annotations, the Secret Manager CSI add-on, or Terraform declaring
`google_container_cluster`. The Helm and workload rules in the main skill apply unchanged; this
file replaces the EKS-specific parts.

## Google Cloud access from pods (SEC-IAM-002)

Use **Workload Identity Federation for GKE**, not key files.

- Cluster `workload_identity_config { workload_pool = "<project>.svc.id.goog" }` and node pools
  with `workload_metadata_config { mode = "GKE_METADATA" }`.
- Either grant IAM directly to the Kubernetes principal
  (`principal://iam.googleapis.com/projects/<number>/locations/global/workloadIdentityPools/<project>.svc.id.goog/subject/ns/<namespace>/sa/<ksa>`),
  or annotate the service account with `iam.gke.io/gcp-service-account` and grant
  `roles/iam.workloadIdentityUser` on that Google service account.
- Flag: a service account key JSON in a Secret or values, `GOOGLE_APPLICATION_CREDENTIALS`
  pointing at a mounted key, or nodes running as the Compute Engine default service account.

## Secrets (SEC-SEC-001)

Prefer the Secret Manager add-on (`secret_manager_config { enabled = true }`) or External Secrets
with a GCP Secret Manager store, authenticated through Workload Identity. A Secret manifest with
real values committed is the same finding as on any cluster.

## Cluster settings to check in Terraform

| Setting | Expect |
|---|---|
| `private_cluster_config` | `enable_private_nodes = true`; a public endpoint only with `master_authorized_networks_config` limited to known ranges |
| `workload_identity_config` | set when any workload calls Google APIs |
| node pool `service_account` | a dedicated least-privilege account, not the Compute Engine default; `oauth_scopes = ["https://www.googleapis.com/auth/cloud-platform"]` with IAM doing the limiting |
| `enable_shielded_nodes` / `shielded_instance_config` | on, with secure boot |
| `enable_legacy_abac` | `false` |
| `master_auth.client_certificate_config` | client certificates off |
| `datapath_provider = "ADVANCED_DATAPATH"` or `network_policy` | on, so NetworkPolicies are enforced |
| `release_channel` and `maintenance_policy` | set deliberately |
| `logging_config.enable_components` | includes `APISERVER` (with `SYSTEM_COMPONENTS`, `WORKLOADS`) |
| `binary_authorization` | `PROJECT_SINGLETON_POLICY_ENFORCE` where the platform requires signed images |
| `deletion_protection` | `true` for production clusters |

## Cost (COST-K8S-001, COST-K8S-002, COST-K8S-003)

Requests and limits apply as written. On **Autopilot**, pods are billed by their requests, so a
missing or inflated request (COST-K8S-001) is a direct cost finding. For Standard clusters, the
Spot shape for non-critical workloads is a node pool with `spot = true`, a matching taint and
toleration, and the cluster autoscaler on.
