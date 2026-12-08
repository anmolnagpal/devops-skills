mock_provider "google" {}

variables {
  name   = "app-test"
  region = "US"
}

run "secure_defaults" {
  command = plan

  assert {
    condition     = google_storage_bucket.this[0].public_access_prevention == "enforced"
    error_message = "The secure default must apply."
  }
}

run "disabled" {
  command = plan

  variables {
    enabled = false
  }

  assert {
    condition     = length(google_storage_bucket.this) == 0
    error_message = "enabled = false must create nothing."
  }
}
