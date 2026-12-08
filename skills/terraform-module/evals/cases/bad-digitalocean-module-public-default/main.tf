resource "digitalocean_spaces_bucket" "this" {
  count = var.enabled ? 1 : 0

  name   = var.name
  region = var.region
  acl    = var.acl
}
