provider "aws" {
  region = "us-east-1"
}

module "bucket" {
  source = "../.."
  name   = "app-example"
}
