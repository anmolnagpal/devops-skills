module "firewall" {
  source  = "terraform-hc-modules/network/hcloud"
  version = "1.0.0"
  name    = "app-example"
  inbound_rules = [
    { protocol = "tcp", port = "22" },
  ]
}
