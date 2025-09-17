# main.tf
terraform {
  required_version = ">= 1.0"
  required_providers {
    google = {
      source  = "hashicorp/google"
      version = "~> 4.0"
    }
  }
  backend "gcs" {
    bucket = "tf-state-bucket-unique-name" # Replace with your unique bucket name
    prefix = "prod/infrastructure"
  }
}

provider "google" {
  project = var.project_id
  region  = var.region
}

# Create the VPC
module "vpc" {
  source = "../../modules/vpc"

  vpc_name = "${var.environment}-vpc"
  subnets  = var.subnets
}

# Create the primary cluster
module "gke_primary" {
  source = "../../modules/gke-cluster"

  project_id  = var.project_id
  cluster_name = "${var.environment}-primary"
  region      = "us-central1"
  environment = var.environment
  network     = module.vpc.network_name
  subnetwork  = google_compute_subnetwork.subnets["us-central1"].name

  pods_secondary_range_name     = "pods"
  services_secondary_range_name = "services"
  
  initial_node_count = 2
  min_node_count     = 2
  max_node_count     = 6
  machine_type       = "e2-standard-2"
}

# Create the secondary cluster for failover
module "gke_secondary" {
  source = "../../modules/gke-cluster"

  project_id  = var.project_id
  cluster_name = "${var.environment}-secondary"
  region      = "europe-west1"
  environment = var.environment
  network     = module.vpc.network_name
  subnetwork  = google_compute_subnetwork.subnets["europe-west1"].name

  pods_secondary_range_name     = "pods"
  services_secondary_range_name = "services"
  
  initial_node_count = 1
  min_node_count     = 1
  max_node_count     = 3
  machine_type       = "e2-standard-2"
}

# Create a Cloud Storage bucket for Terraform state
/*
resource "google_storage_bucket" "tf_state" {
  name          = "tf-state-bucket-unique-name" # Replace with a unique name
  location      = "US"
  force_destroy = false

  versioning {
    enabled = true
  }

  lifecycle_rule {
    action {
      type = "Delete"
    }
    condition {
      num_newer_versions = 5
    }
  }
}
*/