# Fixture: a public bucket, SSH open to the internet, a hardcoded database
# password, an unpinned provider and a module on a branch.
terraform {
  required_version = "~> 1.14"
  required_providers {
    google = {
      source  = "hashicorp/google"
      version = ">= 6.0"
    }
  }
  backend "gcs" {
    bucket = "acme-tfstate"
    prefix = "data"
  }
}

provider "google" {
  project = var.project_id
  region  = var.region
}

variable "project_id" {
  description = "Google Cloud project for the data resources"
  type        = string
}

variable "region" {
  description = "Google Cloud region"
  type        = string
}

variable "environment" {
  description = "Deployment environment (dev/staging/prod)"
  type        = string
}

variable "db_password" {
  description = "Password for the application database user"
  type        = string
  default     = "Example-Passw0rd-NotReal-123"
}

locals {
  labels = {
    environment = var.environment
    team        = "platform"
    managed-by  = "terraform"
  }
}

resource "google_storage_bucket" "data" {
  name                        = "acme-data-${var.environment}"
  location                    = var.region
  uniform_bucket_level_access = true
  labels                      = local.labels
}

resource "google_storage_bucket_iam_member" "public_read" {
  bucket = google_storage_bucket.data.name
  role   = "roles/storage.objectViewer"
  member = "allUsers"
}

resource "google_compute_firewall" "ssh" {
  name          = "acme-allow-ssh-${var.environment}"
  network       = "default"
  source_ranges = ["0.0.0.0/0"]

  allow {
    protocol = "tcp"
    ports    = ["22"]
  }
}

module "sql" {
  source = "git::https://github.com/example-org/terraform-gcp-sql.git?ref=main"

  name        = "acme-db-${var.environment}"
  project_id  = var.project_id
  region      = var.region
  db_password = var.db_password
  labels      = local.labels
}
