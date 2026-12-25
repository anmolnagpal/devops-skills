# DigitalOcean (digitalocean) checks

Read this when the code declares `digitalocean/digitalocean`. The rule IDs are the same ones in
the Rule Catalog; this file says what each one means on DigitalOcean. The cloud-neutral rules
apply unchanged and are not repeated here.

## State

| ID | On DigitalOcean |
|---|---|
| TF-STATE-001 | No remote backend. DigitalOcean has no native backend: the usual choice is Spaces through `backend "s3"` (custom `endpoints.s3`, `skip_credentials_validation`, `skip_region_validation`, `skip_requesting_account_id`, `skip_s3_checksum`), or HCP Terraform, or `pg`. |
| TF-STATE-002 | An `s3` backend on Spaces with no working lock. There is no DynamoDB; `use_lockfile = true` needs conditional writes on the bucket, so confirm the lock works (two concurrent plans) before relying on it, or use a backend with built-in locking (HCP Terraform, `pg`). |
| TF-STATE-003 | A `.tfstate` committed. It holds database passwords and Spaces keys. |

## Providers and modules

| ID | On DigitalOcean |
|---|---|
| TF-PROV-001 | `digitalocean` without a `~>` pin. The provider releases often; pin to the current major. |
| TF-PROV-002 | No `required_version` / `required_providers`. |
| TF-MOD-002 | A module source on a branch or with no ref. |

## Secrets

| ID | On DigitalOcean |
|---|---|
| TF-VAR-001 | An API token in the provider block (`token = "dop_v1_..."`), `spaces_access_id` / `spaces_secret_key` values, a database password, or a private key in `.tf` or `.tfvars`. A committed token must be **revoked** in the control panel; deleting it leaves it in git history. |
| TF-VAR-002 / TF-OUT-002 | Variables or outputs carrying those values without `sensitive = true`, including `digitalocean_database_cluster.<name>.password`, `.uri` and `digitalocean_kubernetes_cluster.<name>.kube_config`. |

Fix pattern: pass the token through `DIGITALOCEAN_TOKEN` (and `SPACES_ACCESS_KEY_ID` /
`SPACES_SECRET_ACCESS_KEY`) from the pipeline secret store; never set `token` in code.

## Network exposure

| ID | On DigitalOcean |
|---|---|
| SEC-PUB-001 | `digitalocean_spaces_bucket` with `acl = "public-read"`, a public-read object, or a `digitalocean_spaces_bucket_policy` allowing `*` principals. |
| SEC-NET-003 | `digitalocean_firewall` with an `inbound_rule` from `0.0.0.0/0` or `::/0` on ports other than 80/443, SSH (22) above all; a Droplet with no firewall at all. |
| SEC-NET-003 | `digitalocean_database_cluster` with no `digitalocean_database_firewall` (trusted sources), which leaves it reachable from the internet with only a password. |
| SEC-NET-003 | Droplets, databases, load balancers or clusters without `vpc_uuid` / `private_network_uuid`, so they land in the region's default VPC with everything else. |

## Encryption and TLS (advisory, no rule ID in this skill)

- `digitalocean_loadbalancer` forwarding plain HTTP with `redirect_http_to_https = false`, or
  HTTPS without a `certificate_name`: note it as an advisory.
- Volumes and Spaces are encrypted at rest by the platform; do not report them.

## Identity

| ID | On DigitalOcean |
|---|---|
| SEC-IAM-001 | A full-access API token used where a custom-scoped token would do (scopes are chosen when the token is created, outside Terraform; say "not assessed" if the code does not show it). |
| SEC-IAM-002 | A long-lived token in CI with no expiry. DigitalOcean has no workload identity federation for CI; use a scoped token with an expiry, stored in the CI secret store, and rotate it. |

## Data protection and logging

| ID | On DigitalOcean |
|---|---|
| TF-RES-002 | No `lifecycle { prevent_destroy = true }` on database clusters, volumes and Spaces buckets holding data; `force_destroy = true` on a bucket with data. |
| SEC-LOG-006 | A public Spaces bucket or load balancer without access logging (`digitalocean_spaces_bucket_logging`). |

Account audit history (the control panel's security history) is not managed in Terraform:
report SEC-LOG-001 as "not assessed".

## Tags

TF-RES-001 on DigitalOcean: `tags` is a list of strings, not a map. Use `env:<name>`,
`owner:<team>` style values and group resources in a `digitalocean_project`.

## Scaffolding defaults

When asked to scaffold on DigitalOcean: Spaces `s3` backend with a tested lock (or HCP
Terraform); `digitalocean` pinned `~>`; token from `DIGITALOCEAN_TOKEN`; a `digitalocean_vpc`
per environment; a firewall per Droplet group; database firewalls with trusted sources only;
`ssh_keys` on Droplets; tags on every resource. Check the registry for the latest versions.
