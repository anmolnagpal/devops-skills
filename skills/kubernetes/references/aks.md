# AKS (Azure Kubernetes Service)

Read this when the cluster is AKS: Helm values or manifests with
`azure.workload.identity/*` labels, `kubernetes.azure.com/*` annotations, the
`secrets-store.csi.k8s.io` driver with the Azure provider, or Terraform declaring
`azurerm_kubernetes_cluster`. The Helm and workload rules in the main skill apply unchanged;
this file replaces the EKS-specific parts.

## Azure access from pods (SEC-IAM-002)

Use **workload identity**, not secrets and not the deprecated pod identity (AAD Pod Identity).

- Service account annotated `azure.workload.identity/client-id: <client-id>`.
- Pod template labelled `azure.workload.identity/use: "true"`.
- A user-assigned managed identity with an `azurerm_federated_identity_credential` whose
  `subject` is `system:serviceaccount:<namespace>:<service-account>` and whose `issuer` is the
  cluster's OIDC issuer URL.
- Flag: client secrets or storage keys in values, Kubernetes Secrets holding Azure
  credentials, or one identity shared by unrelated workloads.

## Secrets (SEC-SEC-001)

Prefer the Key Vault CSI driver (`SecretProviderClass`) or External Secrets with a Key Vault
store, authenticated through workload identity. A Secret manifest with real values committed
is the same finding as on any cluster.

## Cluster settings to check in Terraform

| Setting | Expect |
|---|---|
| `private_cluster_enabled` | `true`, or `api_server_access_profile.authorized_ip_ranges` set. A public API server open to all is the finding. |
| `oidc_issuer_enabled` and `workload_identity_enabled` | both `true` when any workload calls Azure |
| `local_account_disabled` | `true`, with Entra ID RBAC (`azure_active_directory_role_based_access_control`) |
| `azure_policy_enabled` | `true` where the platform enforces policy |
| `oms_agent` or diagnostic settings | control-plane logs (`kube-audit`, `kube-audit-admin`) sent to Log Analytics |
| node pools | system pool separate from user pools; `only_critical_addons_enabled` on the system pool |
| `automatic_upgrade_channel` / `node_os_upgrade_channel` | set deliberately; pair with a maintenance window |

## GitOps on AKS

The managed Flux extension (`azurerm_kubernetes_flux_configuration`) authenticates to Git with
an SSH key or token. That credential must come from Key Vault or a pipeline secret, never a
`.tfvars` value. A key that was committed must be rotated.

## Cost (COST-K8S-001, COST-K8S-003)

Requests and limits apply as written. Spot capacity is a finops question (`COST-K8S-002`), not a review finding here, but the shape is: for non-critical workloads, a Spot user node pool
(`priority = "Spot"`, `eviction_policy = "Delete"`) with a matching toleration, and the
cluster autoscaler on user pools.
