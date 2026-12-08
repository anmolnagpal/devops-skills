provider "hcloud" {
}

module "firewall" {
  source = "../.."
  name   = "app-example"
  inbound_rules = [
    { protocol = "tcp", port = "22", source_ips = ["203.0.113.0/24"] },
  ]
}
