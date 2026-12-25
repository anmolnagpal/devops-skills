# Google Cloud (google) checks

Read this when the code declares `hashicorp/google` or `hashicorp/google-beta`. The rule IDs
are the same ones in the Rule Catalog; this file says what each one means on Google Cloud.
The cloud-neutral rules (variables, outputs, descriptions, pinning) apply unchanged and are not
repeated here.

## State

| ID | On Google Cloud |
|---|---|
| TF-STATE-001 | No `backend "gcs"` (bucket, prefix). Local state in a shared repo. |
| TF-STATE-002 | Locking is built into the `gcs` backend, so do not flag missing locking. Flag a state bucket without `uniform_bucket_level_access`, without `public_access_prevention = "enforced"`, or without versioning: the state holds service account keys and database passwords. |
| TF-STATE-003 | A `.tfstate` committed. |

One state prefix per root (`prefix = "<env>/network"`), so a bad apply in one environment cannot
touch another's state.

## Providers and modules

| ID | On Google Cloud |
|---|---|
| TF-PROV-001 | `google` or `google-beta` without `~>` pins. Majors remove arguments and change defaults; pin both to the same version. |
| TF-PROV-002 | No `required_version` / `required_providers`. |
| TF-MOD-002 | A module source on a branch or with no ref (Git sources are common for GCP modules). Pin a registry `version` or a tag or commit SHA. |

Commit `.terraform.lock.hcl` for every root, locked for each platform that runs Terraform.

## Secrets

| ID | On Google Cloud |
|---|---|
| TF-VAR-001 | A service account key JSON in code or tfvars (`credentials = "..."`, `file("key.json")` committed alongside), a `google_sql_user` password, an API key, or a private key (SSH, TLS, GitOps deploy key). A committed key must be **revoked and rotated**: deleting it leaves it in git history. |
| TF-VAR-002 / TF-OUT-002 | Variables or outputs carrying those values without `sensitive = true`, including `google_service_account_key.<name>.private_key`. |

Fix pattern: store the value in Secret Manager, read it with
`data "google_secret_manager_secret_version"`, mark the variable `sensitive = true`, and
authenticate the pipeline with Workload Identity Federation instead of a key file.

## Network exposure

| ID | On Google Cloud |
|---|---|
| SEC-PUB-001 | A bucket IAM member or binding for `allUsers` or `allAuthenticatedUsers`; `public_access_prevention` not `enforced` on a bucket that holds data. |
| SEC-NET-003 | `google_compute_firewall` with `source_ranges = ["0.0.0.0/0"]` (or `::/0`) allowing ports other than 80/443, SSH (22) and RDP (3389) above all. Prefer IAP TCP forwarding (`35.235.240.0/20`) for admin access. |
| SEC-NET-003 | Cloud SQL with `ip_configuration.ipv4_enabled = true` and `authorized_networks` open to `0.0.0.0/0`, or a database VM with an `access_config` (external IP). Prefer private IP or Private Service Connect. |
| SEC-NET-003 | Workloads in the `default` network, or a network with `auto_create_subnetworks = true`. |

Read the root's `.tfvars` before reporting: many modules default to public and the tfvars turn
it off.

## Encryption (advisory, no rule ID in this skill)

- Google encrypts all data at rest by default; do not report missing customer-managed keys
  unless the repo's own policy requires them (then: no `kms_key_name` / `encryption` block).
- `google_compute_ssl_policy` with `min_tls_version` below `TLS_1_2`, or Cloud SQL with
  `ssl_mode` other than `ENCRYPTED_ONLY` or `TRUSTED_CLIENT_CERTIFICATE_REQUIRED`: note it as an
  advisory.

## Identity

| ID | On Google Cloud |
|---|---|
| SEC-IAM-001 | `roles/owner` or `roles/editor` granted at project, folder or organization level to a person, a group or a workload service account; a custom role with broad permissions. Also flag `google_project_iam_policy` and `_binding` used where `_member` was meant: the authoritative forms remove grants made elsewhere. |
| SEC-IAM-002 | `google_service_account_key` resources, or pipelines and workloads that use key files. Prefer Workload Identity Federation (CI) and Workload Identity (GKE). |

## Data protection and logging

| ID | On Google Cloud |
|---|---|
| TF-RES-002 | `deletion_protection = false` on Cloud SQL, Spanner, Bigtable or GKE; `force_destroy = true` on a bucket with data; no `lifecycle { prevent_destroy = true }` on stateful resources. |
| SEC-LOG-001 | No `google_project_iam_audit_config` enabling Data Access logs for services that hold data (Admin Activity logs are always on and cannot be turned off). |
| SEC-LOG-002 | A subnet with no `log_config` (VPC flow logs) where it carries workload traffic. |
| SEC-LOG-004 | The bucket that a log sink writes to has no `retention_policy` (locked for audit trails) or versioning, so the trail can be deleted. |

## Labels

TF-RES-001 on Google Cloud means labels, not tags: lowercase keys and values. Set them once with
the provider's `default_labels` and add per-resource labels where needed.

## Scaffolding defaults

When asked to scaffold on Google Cloud: `backend "gcs"`; `google` pinned `~>` to the current
major; `project` and `region` as variables; a custom VPC with `auto_create_subnetworks = false`;
private IP for databases; Workload Identity Federation for CI; Secret Manager for secrets;
`default_labels`. Check the registries for the latest versions before pinning.
