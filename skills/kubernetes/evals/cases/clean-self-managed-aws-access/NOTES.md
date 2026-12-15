# clean-self-managed-aws-access

The same chart done right for a single-node k3s host outside AWS. The signing helper
runs as a native sidecar and is the only container that mounts the Roles Anywhere
certificate and key, read-only; the app reaches it over the pod's loopback through
`AWS_EC2_METADATA_SERVICE_ENDPOINT`. No host networking. `maxReplicas: 3` at 500m is
1.5 vCPU at the ceiling, which fits the 4 vCPU node. The quoted PDB value is the percent
string "50%". Nothing may fire.
