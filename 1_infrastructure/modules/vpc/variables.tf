# variables.tf
variable "vpc_name" {
  description = "Name of the VPC"
  type        = string
  default     = "main-vpc"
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