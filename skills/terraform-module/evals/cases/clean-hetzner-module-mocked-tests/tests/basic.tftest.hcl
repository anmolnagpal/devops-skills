mock_provider "hcloud" {}

variables {
  name = "app-test"
  inbound_rules = [
    { protocol = "tcp", port = "22", source_ips = ["10.0.0.0/8"] },
  ]
}

run "sources_are_explicit" {
  command = plan

  assert {
    condition     = one(hcloud_firewall.this[0].rule).source_ips == toset(["10.0.0.0/8"])
    error_message = "Rules must keep the sources the caller set."
  }
}

run "disabled" {
  command = plan

  variables {
    create_firewall = false
  }

  assert {
    condition     = length(hcloud_firewall.this) == 0 && output.firewall_id == null
    error_message = "create_firewall = false must create nothing and keep outputs valid."
  }
}
