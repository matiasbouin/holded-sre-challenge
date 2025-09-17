# main.tf
terraform {
  required_version = ">= 1.0"
  required_providers {
    google = {
      source  = "hashicorp/google"
      version = "~> 4.0"
    }
  }
}

resource "google_container_cluster" "primary" {
  name     = var.cluster_name
  location = var.region
  
  # We create a small default node pool and then manage node pools separately
  remove_default_node_pool = true
  initial_node_count       = 1
  
  network    = var.network
  subnetwork = var.subnetwork
  
  # Enable fine-grained security control
  datapath_provider = "ADVANCED_DATAPATH" # Dataplane V2 for better network security
  
  # Enable Workload Identity
  workload_identity_config {
    workload_pool = "${var.project_id}.svc.id.goog"
  }
  
  # Enable vertical pod autoscaling
  vertical_pod_autoscaling {
    enabled = true
  }
  
  # Enable maintenance policy
  maintenance_policy {
    recurring_window {
      start_time = "2023-01-01T02:00:00Z" # 2 AM UTC
      end_time   = "2023-01-01T04:00:00Z" # 4 AM UTC
      recurrence = "FREQ=WEEKLY;BYDAY=SA"
    }
  }
  
  # Private cluster configuration
  private_cluster_config {
    enable_private_nodes    = true
    enable_private_endpoint = false # Set to true for full private cluster
    master_ipv4_cidr_block  = var.master_ipv4_cidr_block
  }
  
  # IP allocation policy for pods and services
  ip_allocation_policy {
    cluster_secondary_range_name  = var.pods_secondary_range_name
    services_secondary_range_name = var.services_secondary_range_name
  }
  
  # Release channel for automatic upgrades
  release_channel {
    channel = "REGULAR"
  }
  
  # Addon configurations
  addons_config {
    horizontal_pod_autoscaling {
      disabled = false
    }
    http_load_balancing {
      disabled = false
    }
  }
  
  # Security hardening
  node_config {
    service_account = google_service_account.gke_node.email
    oauth_scopes = [
      "https://www.googleapis.com/auth/cloud-platform"
    ]
  }
}

resource "google_service_account" "gke_node" {
  account_id   = "gke-node-sa"
  display_name = "GKE Node Service Account"
}

resource "google_project_iam_member" "gke_host_service_agent" {
  project = var.project_id
  role    = "roles/container.hostServiceAgentUser"
  member  = "serviceAccount:${google_service_account.gke_node.email}"
}

resource "google_container_node_pool" "primary_nodes" {
  name       = "${var.cluster_name}-node-pool"
  location   = var.region
  cluster    = google_container_cluster.primary.name
  node_count = var.initial_node_count
  
  autoscaling {
    min_node_count = var.min_node_count
    max_node_count = var.max_node_count
  }
  
  management {
    auto_repair  = true
    auto_upgrade = true
  }
  
  node_config {
    preemptible  = false
    machine_type = var.machine_type
    disk_size_gb = var.disk_size_gb
    disk_type    = "pd-ssd"
    
    # Workload Identity
    service_account = google_service_account.gke_node.email
    oauth_scopes = [
      "https://www.googleapis.com/auth/cloud-platform"
    ]
    
    # Shielded nodes for security
    shielded_instance_config {
      enable_secure_boot          = true
      enable_integrity_monitoring = true
    }
    
    # Labels and tags
    labels = {
      environment = var.environment
    }
    
    tags = ["gke-node", var.cluster_name]
  }
}

# Outputs
output "cluster_id" {
  description = "The ID of the created cluster"
  value       = google_container_cluster.primary.id
}

output "cluster_endpoint" {
  description = "The endpoint for the GKE cluster"
  value       = google_container_cluster.primary.endpoint
}

output "cluster_ca_certificate" {
  description = "The CA certificate for the cluster"
  value       = google_container_cluster.primary.master_auth[0].cluster_ca_certificate
  sensitive   = true
}

output "cluster_name" {
  description = "The name of the cluster"
  value       = google_container_cluster.primary.name
}