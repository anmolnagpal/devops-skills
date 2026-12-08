# Fixture: should produce ZERO findings.
terraform {
  required_version = "~> 1.14"
  required_providers {
    google = {
      source  = "hashicorp/google"
      version = "~> 8.0"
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

  default_labels = {
    environment = var.environment
    team        = "platform"
    managed-by  = "terraform"
  }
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

variable "app_subnet_cidr" {
  description = "CIDR range of the application subnet"
  type        = string
}

resource "google_project_iam_audit_config" "storage" {
  project = var.project_id
  service = "storage.googleapis.com"

  audit_log_config {
    log_type = "DATA_READ"
  }

  audit_log_config {
    log_type = "DATA_WRITE"
  }
}

resource "google_compute_network" "main" {
  name                    = "acme-${var.environment}"
  auto_create_subnetworks = false
}

resource "google_compute_subnetwork" "app" {
  name                     = "acme-app-${var.environment}"
  network                  = google_compute_network.main.id
  region                   = var.region
  ip_cidr_range            = var.app_subnet_cidr
  private_ip_google_access = true

  log_config {
    aggregation_interval = "INTERVAL_5_MIN"
    flow_sampling        = 0.5
  }
}

# 35.235.240.0/20 is Google's fixed IAP TCP forwarding range, not an environment value.
resource "google_compute_firewall" "iap_ssh" {
  name          = "acme-allow-iap-ssh-${var.environment}"
  network       = google_compute_network.main.name
  source_ranges = ["35.235.240.0/20"]

  allow {
    protocol = "tcp"
    ports    = ["22"]
  }
}

resource "google_storage_bucket" "data" {
  name                        = "acme-data-${var.environment}"
  location                    = var.region
  uniform_bucket_level_access = true
  public_access_prevention    = "enforced"

  versioning {
    enabled = true
  }

  lifecycle {
    prevent_destroy = true
  }
}
