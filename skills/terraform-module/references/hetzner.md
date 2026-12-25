# terraform-hc-modules conventions (Hetzner Cloud)

Read this for modules in the [terraform-hc-modules](https://github.com/terraform-hc-modules)
layout: repos named `terraform-hcloud-<service>`, provider `hetznercloud/hcloud` (object
storage uses the MinIO provider against Hetzner's S3 endpoint). These conventions are in
addition to the core rules in SKILL.md; the rule IDs are the same.

## Layout

- One repo groups related resources, each in a submodule under `modules/<name>/` with its
  own `versions.tf`. The root wires them: `terraform-hcloud-network` has `modules/vpc`,
  `firewall`, `firewall-attachment`, `load-balancer`; `terraform-hcloud-compute` has
  `server`, `volume`, `ssh-key`, `placement-group`.
- `wrappers/` is a `for_each` wrapper over the root module.
- New repos start from `terraform-module-template`.

## Toggles (TFMOD-TOG-002)

Each submodule takes `create` (bool). The root exposes one flag per feature,
`create_<feature>` (`create_server`, `create_firewall`, `create_volume`), passed as the
submodule's `create`. That is this family's toggle: do not ask for a single `enabled`. Check
that every resource in a submodule is gated by `create`, and that root outputs survive
each `create_<feature> = false` (TFMOD-TOG-001).

## Labels and naming

- Resources take `labels = var.labels` (a `map(string)` with key and value validation).
- `terraform-hcloud-labels` builds names and labels (`name`, `environment`, `project`,
  `owner`, `managed_by`, `label_order`, `extra_labels`, `enabled`; outputs `id` and
  `labels`). Resource modules do not call it yet; the caller passes its `labels` output.
  Do not report that as a finding.
- Names: the root `name`, with suffixes for derived resources
  (`coalesce(var.firewall_name, "${var.name}-firewall")`).

## Versions

- `required_version = ">= 1.10.0"` in the root.
- `hcloud = { source = "hetznercloud/hcloud", version = ">= <floor>" }`. Submodules and
  examples sometimes declare older floors (`>= 1.45` under a root `>= 1.70`); the root
  floor wins for consumers, so align the submodules and examples with it (TFMOD-VER-001
  advisory).
- `datacenter` on servers and primary IPs is deprecated since hcloud 1.67.0 (Hetzner removes
  datacenters from the API on 2026-07-01); use `location`.

## Secure defaults to check (TFMOD-SAFE-001)

| Resource | Default should be |
|---|---|
| Firewall rule | `source_ips` has no default of `["0.0.0.0/0", "::/0"]`: a rule that sets only a port opens it to the internet. Require the caller to name sources, or default to none |
| Server | `public_net` is an input. With no `public_net` block the provider creates and assigns a public IPv4 and IPv6, so an empty default means a public server: fine for a general compute module when the description says so, a finding when the module hides the block. `delete_protection` and `rebuild_protection` move together (Hetzner requires equal values) |
| Server, volume | `backups` off is acceptable as a default for cost; say so in the description |
| Object storage bucket | `acl = "private"` by default, `public-read` only on request; versioning available |
| Load balancer | private network attachment available; public interface an explicit input |
| SSH key | the module takes a public key only; a variable that accepts a private key is TF-VAR-002 at least |

## Examples and tests

- Many examples per repo (`simple`, `complete`, one per feature such as `with-nat-gateway`,
  `private-only`). Each calls `source = "../../"` and has `provider "hcloud" {}`.
- Tests: `tests/*.tftest.hcl`. The good ones use `mock_provider "hcloud"` (network's
  `provider_parity` and `validations`). A test that configures `provider "hcloud" { token =
  "dummy" }` and runs `command = plan` without a mock calls the Hetzner API and fails in CI
  with no token: TFMOD-TEST-001.

## Repository files

- `README.md` (terraform-docs via `.terraform-docs.yml`); no `README.yaml` yet.
- `.tflint.hcl`, `.tfsec.yml`, `.editorconfig`; few repos have `.pre-commit-config.yaml`.
- Workflows: shared `tf-checks.yml@v2` (one job per example), `security-checkov.yml@v2`,
  `pr-checks.yml@v2`, `pr-auto-merge.yml@v2`, plus a repo-local `ci.yml`. Review action
  pinning with `/devops-skills:github-actions`: `ci.yml` uses tags (`actions/checkout@v7`).
- Releases are label driven: the repo's own `tag-release.yml` tags the next version from the
  PR label `major`, `minor` or `patch` on merge and writes `CHANGELOG.md`. No label, no
  release (TFMOD-REL-001). `.releaserc.json` is present but no workflow runs
  semantic-release.
