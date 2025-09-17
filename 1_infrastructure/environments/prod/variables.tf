# variables.tf
variable "project_id" {
  description = "The GCP project ID"
  type        = string
}

variable "region" {
  description = "The default GCP region"
  type        = string
  default     = "us-central1"
}

variable "environment" {
  description = "The environment name"
  type        = string
  default     = "prod"
}

variable "subnets" {
  description = "List of subnets to create"
  type = list(object({
    name             = string
    cidr             = string
    region           = string
    secondary_ranges = list(object({
      range_name = string
      cidr       = string
    }))
  }))
  default = [
    {
      name   = "us-central1-subnet"
      cidr   = "10.0.1.0/24"
      region = "us-central1"
      secondary_ranges = [
        {
          range_name = "pods"
          cidr       = "10.1.0.0/16"
        },
        {
          range_name = "services"
          cidr       = "10.2.0.0/16"
        }
      ]
    },
    {
      name   = "europe-west1-subnet"
      cidr   = "10.0.2.0/24"
      region = "europe-west1"
      secondary_ranges = [
        {
          range_name = "pods"
          cidr       = "10.3.0.0/16"
        },
        {
          range_name = "services"
          cidr       = "10.4.0.0/16"
        }
      ]
    }
  ]
}