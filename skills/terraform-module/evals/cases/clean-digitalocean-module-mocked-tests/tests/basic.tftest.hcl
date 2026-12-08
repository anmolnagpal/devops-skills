mock_provider "digitalocean" {}

variables {
  name   = "app-test"
  region = "nyc3"
}

run "secure_defaults" {
  command = plan

  assert {
    condition     = digitalocean_spaces_bucket.this[0].acl == "private"
    error_message = "The secure default must apply."
  }
}

run "disabled" {
  command = plan

  variables {
    enabled = false
  }

  assert {
    condition     = length(digitalocean_spaces_bucket.this) == 0
    error_message = "enabled = false must create nothing."
  }
}
