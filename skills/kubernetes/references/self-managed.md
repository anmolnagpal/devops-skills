# Self-managed clusters (k3s, RKE2, kubeadm)

Read this when the cluster is not a cloud provider's managed product: k3s or RKE2 on a VM
or bare metal, kubeadm on premises, often a single node. Signals: `k3s.io/*` or
`rke2.io/*` node labels, the `local-path` storage class, `/etc/rancher/k3s/` or
`/etc/rancher/rke2/` paths, `--kubelet-arg` in install config, `rolesanywhere` ARNs, and
no EKS, AKS, GKE or DOKS signal. The Helm and workload rules in the main skill apply
unchanged; this file replaces the EKS-specific parts.

## AWS access from pods (SEC-IAM-002, SEC-K8S-002)

EKS Pod Identity only exists on EKS. IRSA-style web identity works elsewhere only if the
cluster publishes its service account issuer and runs the pod identity webhook, which
most single-node clusters do not. Use IAM Roles Anywhere instead: an X.509 certificate
from a CA registered as a trust anchor, exchanged for short-lived role credentials.

Run the credential helper as a sidecar with `aws_signing_helper serve`. It listens on
`127.0.0.1:9911` (change with `--port`) with an IMDSv2-compatible API and refreshes the
credentials before they expire. Containers in the pod share the loopback interface, so
the app container sets `AWS_EC2_METADATA_SERVICE_ENDPOINT=http://127.0.0.1:9911` (no
trailing slash) and the SDK finds the credentials with no code change.

```yaml
initContainers:
  - name: aws-signing-helper          # native sidecar: starts before the app, stops after it
    image: <registry>/aws-signing-helper:<version, checked>
    restartPolicy: Always
    args:
      - serve
      - --certificate=/etc/rolesanywhere/tls.crt
      - --private-key=/etc/rolesanywhere/tls.key
      - --trust-anchor-arn=<trust anchor ARN>
      - --profile-arn=<profile ARN>
      - --role-arn=<role ARN>
    volumeMounts:
      - name: rolesanywhere-cert
        mountPath: /etc/rolesanywhere
        readOnly: true
containers:
  - name: app
    env:
      - name: AWS_EC2_METADATA_SERVICE_ENDPOINT
        value: http://127.0.0.1:9911
volumes:
  - name: rolesanywhere-cert
    secret:
      secretName: <app>-rolesanywhere   # delivered by External Secrets or cert-manager, not committed
```

Report:

- **SEC-IAM-002**: static `AWS_ACCESS_KEY_ID` / `AWS_SECRET_ACCESS_KEY` in the pod; or the
  Roles Anywhere private key mounted into the app container, or into any container other
  than the helper, or mounted without `readOnly: true`. The key is the long-lived
  credential here; only the helper should be able to read it.
- **SEC-K8S-002**: `hostNetwork: true` on the pod that runs the helper. `serve` binds to
  loopback, and with host networking that is the node's loopback, so every host-network
  pod and every process on the node can take the role's credentials. Never accept
  host networking as the way to share the endpoint.

Every container in the pod can reach the endpoint, so give each workload its own role,
scoped to what it calls.

## Pulling from ECR

Configure the kubelet image credential provider on each node: the
`ecr-credential-provider` binary (from `kubernetes/cloud-provider-aws`) in the directory
named by `--image-credential-provider-bin-dir`, and a `CredentialProviderConfig` named by
`--image-credential-provider-config` with `matchImages` for `*.dkr.ecr.*.amazonaws.com`.
On k3s and RKE2 both flags go through `--kubelet-arg`. The provider needs AWS
credentials on the node; Roles Anywhere works there too, through a profile whose
`credential_process` runs the signing helper, selected with `AWS_PROFILE` in the
provider's `env`.

A static ECR password in an image pull secret or in the k3s `registries.yaml` stops
working when the 12-hour ECR token expires. Flag it as an outage waiting to happen.

**Testing gotcha.** `crictl pull` talks to the container runtime directly and never calls
the kubelet's credential provider, so it fails on a private ECR image even when kubelet
pulls work. Test with a pod that uses the image and read its events instead.

## Capacity (ARCH-SCAL-002)

A single node, or a fixed set with no cluster autoscaler, is the whole capacity. Add up
`maxReplicas` times each pod's requests, for every HPA that can scale at once, and compare
with the nodes' allocatable CPU and memory less what system pods already request. Past
that, extra replicas sit in `Pending` and add nothing. Size `maxReplicas` to what fits.

## Helm over slow links

Over a high-latency tunnel to the API server, `helm upgrade` can stall while it downloads
the OpenAPI schema to validate the rendered manifests. `--disable-openapi-validation`
skips that step. Only use it when the same chart is validated elsewhere (CI runs
`helm lint` and a schema check on the rendered output); the API server still rejects an
invalid object, just later and with a less helpful message.

## Cost (COST-K8S-001, COST-K8S-003)

Requests and limits apply as written. There is no spot capacity to buy, so COST-K8S-002
does not apply; say so instead of reporting it.
