# clouddrove terraform-aws-* conventions

Read this for modules in the [clouddrove](https://github.com/clouddrove) AWS family: repos
named `terraform-aws-<service>`, published as `clouddrove/<service>/aws`. These add to the
core rules in SKILL.md; the rule IDs are the same.

## Labels and naming

Each module calls the shared labels module and uses it for names and tags:

```hcl
module "labels" {
  source      = "clouddrove/labels/aws"
  version     = "1.3.1"   # check the registry for the latest before pinning
  name        = var.name
  repository  = var.repository
  environment = var.environment
  managedby   = var.managedby
  label_order = var.label_order
}
```

Resources use `module.labels.id` for names and `module.labels.tags` for tags. Standard
variables: `name`, `repository`, `environment`, `label_order`, `managedby`, `tags`,
`enabled`. **TFMOD-DOC-001:** `repository` must default to this repo's URL.

## Versions

- `required_version = ">= 1.10.0"`.
- `hashicorp/aws` with a floor (`>= 5.80.0`). With aws 6 current, TFMOD-VER-003 applies
  until an example or test has run on 6.x.

## Outputs

`join("", aws_s3_bucket.this[*].id)` and `try(aws_s3_bucket.this[0].id, null)` both survive
`enabled = false`. A bare `aws_s3_bucket.this[0].id` does not (TFMOD-TOG-001).

## Secure defaults to check (TFMOD-SAFE-001)

| Resource | Default should be |
|---|---|
| S3 | public access block on, SSE on (KMS where a key is passed), HTTPS-only bucket policy, versioning on, ACLs disabled (`BucketOwnerEnforced`) |
| RDS / Aurora | `publicly_accessible = false`, `storage_encrypted = true`, deletion protection on, IAM auth available |
| EC2 / launch templates | IMDSv2 required (`http_tokens = "required"`), EBS encrypted, no public IP by default |
| Security groups | no `0.0.0.0/0` ingress default |
| EKS | private endpoint on, public endpoint off or CIDR-limited, secrets encryption, control plane logs |
| Any data resource | logging and KMS key inputs available |

## Repository files

- `examples/<scenario>/` per feature (`basic`, `complete`, ...), `source = "../.."`.
- `tests/basic.tftest.hcl` today is a plan with no `mock_provider`, which needs AWS
  credentials in CI: TFMOD-TEST-001. Suggest `mock_provider "aws" {}` plus assertions.
- `wrappers/` holds a `for_each` wrapper over the module (`items` map). That is a
  convenience of the module repo, not the `_modules/` pattern of `/devops-skills:terraform-wrapper`.
- `README.yaml` source for the generated README; `.releaserc.json` and `commitlint` drive
  releases; workflows call `clouddrove/github-shared-workflows`.
