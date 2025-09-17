# outputs.tf
output "vpc_id" {
  description = "The ID of the VPC"
  value       = module.vpc.vpc_id
}

output "primary_cluster_endpoint" {
  description = "The endpoint for the primary GKE cluster"
  value       = module.gke_primary.cluster_endpoint
}

output "secondary_cluster_endpoint" {
  description = "The endpoint for the secondary GKE cluster"
  value       = module.gke_secondary.cluster_endpoint
}

output "primary_cluster_name" {
  description = "The name of the primary cluster"
  value       = module.gke_primary.cluster_name
}

output "secondary_cluster_name" {
  description = "The name of the secondary cluster"
  value       = module.gke_secondary.cluster_name
}