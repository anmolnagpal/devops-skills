provider "digitalocean" {
}

module "bucket" {
  source = "../.."
  name   = "app-example"
  region = "nyc3"
}
