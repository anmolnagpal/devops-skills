# terraform-gcloud-modules conventions

Read this for modules in the [terraform-gcloud-modules](https://github.com/terraform-gcloud-modules)
family: repos named `terraform-gcp-<service>`. Most repos in the org are private; this
covers the public layout (`terraform-module-template`, `terraform-gcp-vpc`,
`terraform-gcp-subnet`, `terraform-gcp-labels`). These add to the core rules in SKILL.md; the
rule IDs are the same.

## Labels and naming

The labels module is consumed from Git with a tag, not from the registry:

```hcl
module "labels" {
  source      = "git::https://github.com/terraform-gcloud-modules/terraform-gcp-labels.git?ref=v0.0.1"
  name        = var.name
  environment = var.environment
  label_order = var.label_order
}
```

A Git source must pin `?ref=` to a tag (or a commit). A branch ref or no ref is
TFMOD-VER-001 for that module call. Names come from `module.labels.id`. GCP label keys
and values must be lowercase; check whatever map is passed to `labels` arguments.

Standard variables: `name`, `environment`, `label_order`, `project_id`, `module_enabled`.

## Versions

- `required_version = ">= 1.14, < 2.0"`.
- `hashicorp/google` with a floor and a ceiling (`>= 4.64, < 9`). This is the shape the core
  rules ask for; check the ceiling still sits above the newest tested major.

## Toggle and outputs

The toggle is `module_enabled` (not `enabled`); accept it for TFMOD-TOG-002. Outputs use
`try(google_compute_network.vpc[0].id, null)`.

## Secure defaults to check (TFMOD-SAFE-001)

| Resource | Default should be |
|---|---|
| VPC | `auto_create_subnetworks = false`, `delete_default_routes_on_create` available |
| Subnet | Private Google Access on, flow logs available |
| Firewall rules | no `0.0.0.0/0` source on SSH or RDP by default |
| Cloud SQL | no public IP (`ipv4_enabled = false`), private network or PSC, `require_ssl` / `ssl_mode = ENCRYPTED_ONLY`, deletion protection on, backups on |
| Cloud Storage | uniform bucket-level access, public access prevention `enforced`, versioning available |
| GKE | private nodes, Workload Identity, shielded nodes, no legacy ABAC |
| Compute instance | shielded VM, OS Login, no external IP by default, no default service account with full scopes |

## Repository files

- `examples/basic`, `examples/complete`.
- No `tests/` in the public repos: TFMOD-TEST-001. Suggest `mock_provider "google" {}` with
  assertions on the defaults above.
- Modules are not published to the registry; consumers use Git refs, so tags must follow
  semantic versioning and never move.
