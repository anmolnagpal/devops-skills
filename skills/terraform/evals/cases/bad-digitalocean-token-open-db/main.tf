# Fixture: an API token in the provider block, a database reachable from the
# internet, SSH open to everyone, a public Spaces bucket and an unpinned provider.
terraform {
  required_version = "~> 1.14"
  required_providers {
    digitalocean = {
      source  = "digitalocean/digitalocean"
      version = ">= 2.0"
    }
  }
  backend "s3" {
    bucket                      = "acme-tfstate"
    key                         = "data.tfstate"
    region                      = "us-east-1"
    endpoints                   = { s3 = "https://nyc3.digitaloceanspaces.com" }
    use_lockfile                = true
    skip_credentials_validation = true
    skip_region_validation      = true
    skip_requesting_account_id  = true
    skip_s3_checksum            = true
  }
}

provider "digitalocean" {
  token = "dop_v1_0000000000000000000000000000000000000000000000000000000000000000"
}

variable "region" {
  description = "DigitalOcean region"
  type        = string
}

variable "environment" {
  description = "Deployment environment (dev/staging/prod)"
  type        = string
}

resource "digitalocean_database_cluster" "app" {
  name       = "acme-db-${var.environment}"
  engine     = "pg"
  version    = "17"
  size       = "db-s-1vcpu-2gb"
  region     = var.region
  node_count = 1
  tags       = ["env:${var.environment}", "team:platform"]
}

resource "digitalocean_spaces_bucket" "uploads" {
  name   = "acme-uploads-${var.environment}"
  region = var.region
  acl    = "public-read"
}

resource "digitalocean_firewall" "web" {
  name = "acme-web-${var.environment}"
  tags = ["env:${var.environment}"]

  inbound_rule {
    protocol         = "tcp"
    port_range       = "22"
    source_addresses = ["0.0.0.0/0", "::/0"]
  }
}
