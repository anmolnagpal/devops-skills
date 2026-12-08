# terraform-do-modules conventions

Read this for modules in the [terraform-do-modules](https://github.com/terraform-do-modules)
family: repos named `terraform-digitalocean-<service>`, published as
`terraform-do-modules/<service>/digitalocean`. These add to the core rules in SKILL.md; the
rule IDs are the same.

## Labels and naming

The labels module call lives in its own `labels.tf`:

```hcl
module "labels" {
  source      = "terraform-do-modules/labels/digitalocean"
  version     = "1.0.8"   # check the registry for the latest before pinning
  name        = var.name
  environment = var.environment
  managedby   = var.managedby
  label_order = var.label_order
}
```

Names come from `module.labels.id` (outputs: `id`, `name`, `environment`, `managedby`).
Standard variables: `name`, `environment`, `label_order`, `managedby`, `enabled`, `tags`.
DigitalOcean tags are a list of strings, not a map; resources take `var.tags`.

## Versions

- `required_version = ">= 1.10.0"`.
- `digitalocean/digitalocean` with a floor (`>= 2.70.0`). Check the current major before
  judging TFMOD-VER-003.

## Toggle and outputs

Resources use `count = var.enabled == true ? <n> : 0`. Splat outputs
(`digitalocean_droplet.main[*].id`) survive `enabled = false`; `[0]` without `try()` does
not (TFMOD-TOG-001).

## Secure defaults to check (TFMOD-SAFE-001)

| Resource | Default should be |
|---|---|
| Droplet | attached to a VPC, monitoring on, backups available, SSH keys only (no password), firewall module or rules expected |
| Firewall | no `0.0.0.0/0` / `::/0` inbound on SSH or database ports by default |
| Database cluster | private networking (`private_network_uuid`), trusted sources (database firewall) set, no public access by default |
| Kubernetes (DOKS) | VPC set, auto-upgrade and surge upgrade on, HA control plane available |
| Spaces | private ACL, CORS empty by default, versioning available |
| Load balancer | HTTPS redirect, TLS certificate input, no plain HTTP forwarding by default |

## Repository files

- `examples/basic`, `examples/complete`, often `examples/terragrunt`.
- `tests/basic.tftest.hcl` is a plan with no `mock_provider`; it needs a DigitalOcean token
  in CI: TFMOD-TEST-001. Suggest `mock_provider "digitalocean" {}` plus assertions.
- `wrappers/` is a `for_each` wrapper over the module, not the `_modules/` pattern.
- `README.yaml`, `.releaserc.json`, `.pre-commit-config.yaml`; workflows include
  `tf-checks`, `checkov`, `module-test-harness`, `tag-release`.
- Releases are label driven: `tag-release.yml` calls `release-tag.yml@v2`, which picks the
  version from the PR label (`major`, `minor`, `patch`) and does not read
  `.releaserc.json`. No label, no release (TFMOD-REL-001).
