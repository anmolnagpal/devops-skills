provider "google" {
  project = "example-project"
}

module "bucket" {
  source = "../.."
  name   = "app-example"
  region = "US"
}
