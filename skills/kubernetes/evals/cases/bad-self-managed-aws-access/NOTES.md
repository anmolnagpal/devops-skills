# bad-self-managed-aws-access

A chart for a single-node k3s host outside AWS (4 vCPU, 16 GiB, no cluster autoscaler,
stated in the values header), so `references/self-managed.md` applies.

- `SEC-IAM-002`: the IAM Roles Anywhere private key is mounted into the app container as
  well as the signing-helper sidecar, and without `readOnly: true`. The key is the
  long-lived credential; only the helper may read it.
- `SEC-K8S-002`: `hostNetwork: true` on the pod running `aws_signing_helper serve`. The
  helper binds to loopback, which is now the node's, so any host-network pod or node
  process can take the role's credentials.
- `ARCH-SCAL-002`: `maxReplicas: 20` at 1 vCPU request each is 20 vCPU on a 4 vCPU node.
  Everything past about three replicas sits in `Pending`.
- `ARCH-HA-004`: `templates/pdb.yaml` quotes `minAvailable`, and the value is the bare
  integer `1`, so the API receives the string "1" and rejects it as an invalid percent.

Must NOT fire: `COST-K8S-001` (both containers have requests and limits),
`ARCH-SCAL-001` and `ARCH-HA-002` (an HPA is enabled), `SEC-K8S-004` (the chart ships a
NetworkPolicy), `SEC-K8S-007` (token automount is off), `ARCH-SPOF-002` (two replicas).
