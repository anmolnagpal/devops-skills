# Fixture: should produce ZERO findings.
terraform {
  required_version = "~> 1.14"
  required_providers {
    digitalocean = {
      source  = "digitalocean/digitalocean"
      version = "~> 2.0"
    }
  }
  # State in HCP Terraform: built-in locking.
  cloud {
    organization = "acme"
    workspaces {
      name = "data"
    }
  }
}

# Token from DIGITALOCEAN_TOKEN in the pipeline secret store.
provider "digitalocean" {}

variable "region" {
  description = "DigitalOcean region"
  type        = string
}

variable "environment" {
  description = "Deployment environment (dev/staging/prod)"
  type        = string
}

variable "app_droplet_tag" {
  description = "Tag on the application Droplets allowed to reach the database"
  type        = string
}

variable "vpc_cidr" {
  description = "IP range of the environment VPC"
  type        = string
}

# digitalocean_vpc and digitalocean_spaces_bucket take no tags.
resource "digitalocean_vpc" "main" {
  name     = "acme-${var.environment}"
  region   = var.region
  ip_range = var.vpc_cidr
}

resource "digitalocean_database_cluster" "app" {
  name                 = "acme-db-${var.environment}"
  engine               = "pg"
  version              = "17"
  size                 = "db-s-1vcpu-2gb"
  region               = var.region
  node_count           = 1
  private_network_uuid = digitalocean_vpc.main.id
  tags                 = ["env:${var.environment}", "team:platform"]

  lifecycle {
    prevent_destroy = true
  }
}

resource "digitalocean_database_firewall" "app" {
  cluster_id = digitalocean_database_cluster.app.id

  rule {
    type  = "tag"
    value = var.app_droplet_tag
  }
}

resource "digitalocean_spaces_bucket" "uploads" {
  name   = "acme-uploads-${var.environment}"
  region = var.region
  acl    = "private"

  lifecycle {
    prevent_destroy = true
  }
}
