# Cluster upgrade: pre-flight and sequencing

Read this when asked to plan or review a managed Kubernetes version upgrade (EKS,
AKS, GKE) or a self-managed one. It covers what to check before the control plane
moves and the order of changes. It does not replace the cloud's own upgrade notes.

## Rules

- One minor version per upgrade (1.33 to 1.34). The control plane cannot skip a minor,
  and it cannot be downgraded once upgraded.
- Upgrade the lowest environment first (dev, then stage, then prod) and bring
  environments to the same version before prod moves.
- Every step is a change in code (Terraform, Helm values) that goes through review and
  CI. No console clicks, no `eksctl upgrade`, `az aks upgrade` or `gcloud container
  clusters upgrade` run by hand outside the pipeline.

## Pre-flight (all must pass before the control plane moves)

| Check | How | Fails when |
|---|---|---|
| Removed APIs | `pluto detect-files -d <manifests> --target-versions k8s=v<target>.0 -o wide`; for charts, `helm template <chart> -f <values>` piped to `pluto detect - --target-versions k8s=v<target>.0`; with cluster read access, `pluto detect-api-resources --target-versions k8s=v<target>.0` | Any apiVersion removed in the target is still used |
| Add-on compatibility | List every managed add-on (EKS add-ons, AKS extensions, GKE add-ons) and every Helm release that runs in the cluster: CNI, CoreDNS, kube-proxy, CSI drivers, autoscaler or Karpenter, ingress controller, cert-manager, external-dns, metrics-server, GitOps controller. Read each project's compatibility matrix | The target is not listed, or the compatibility is unknown |
| Node skew | Compare node versions (AMI, node image, kubelet) with the target | A node is newer than the control plane, or more than 3 minors older after the upgrade (the kubelet skew limit since 1.28; check the cloud's own limit) |
| Disruption budgets | Find `PodDisruptionBudget`s with `maxUnavailable: 0`, or `minAvailable` equal to the replica count or `100%` | Any of them on a workload that must be drained (see ARCH-HA-004 for values the API rejects) |
| Upgrade notes | Kubernetes changelog "Urgent upgrade notes" for the target, plus the cloud's release notes for that version | A listed change affects a resource in the repo |
| Supported target | `aws eks describe-cluster-versions`, `az aks get-versions --location <region>`, `gcloud container get-server-config --region <region>` | The cloud no longer offers the target, or it is near end of support |

Fix failures before the upgrade, as their own changes: API migrations, add-on bumps,
PDB changes. Re-run the pre-flight after they land.

## Order of changes (per environment)

1. Add-ons whose current version does not support the target, bumped to a version that
   supports both current and target.
2. Control plane version.
3. Remaining add-ons, to the versions the cloud recommends for the target (EKS add-on
   defaults, AKS and GKE manage most of theirs).
4. Node groups or node pools: version, AMI or node image. Surge or max-unavailable
   settings decide how fast nodes roll; drains respect the PDBs checked above.

One change per step. Do not start the next step until the previous one is applied and
the health check passes.

## Health check between steps

- Control plane and nodes report the expected versions.
- All nodes `Ready`; no pods stuck `Pending`, `CrashLoopBackOff` or `ImagePullBackOff`.
- Add-on pods running at their new versions (CNI and CoreDNS first).
- Error rate and latency of the main services back to normal for at least 5 minutes.

On failure: stop. Add-ons and node groups can be rolled back to the previous version;
the control plane cannot. Fix forward for control plane issues.

## Cloud notes

- **EKS**: managed add-ons (`vpc-cni`, `coredns`, `kube-proxy`, `aws-ebs-csi-driver`,
  `eks-pod-identity-agent`) each have a version per Kubernetes minor:
  `aws eks describe-addon-versions --kubernetes-version <target> --addon-name <name>`.
  Managed node groups with a custom launch template need the AMI for the target. EKS
  upgrade insights (`aws eks list-insights`) list deprecated API use seen by the cluster.
- **AKS**: the control plane and node pools upgrade separately (`--control-plane-only`
  in Terraform terms: bump `kubernetes_version`, then each pool's
  `orchestrator_version`). Set `max_surge` on pools. Planned maintenance windows apply
  to auto-upgrades; turn auto-upgrade off or align it while you upgrade by hand.
- **GKE**: release channels upgrade automatically. For a controlled upgrade, pin the
  version or set a maintenance exclusion, then bump `min_master_version` and each node
  pool's `version`. Surge upgrade settings (`max_surge`, `max_unavailable`) control the
  node roll.
- **Self-managed** (k3s, RKE2, kubeadm): upgrade server nodes one at a time, then agents.
  See [`self-managed.md`](self-managed.md).
