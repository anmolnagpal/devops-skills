resource "google_storage_bucket" "this" {
  count = var.enabled ? 1 : 0

  name                        = var.name
  location                    = var.region
  uniform_bucket_level_access = true
  public_access_prevention    = var.public_access_prevention
}
