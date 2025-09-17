# Infrastructure as Code with Terraform

This directory contains Terraform code to provision a multi-region GKE infrastructure on GCP.

## Architecture Overview

The infrastructure consists of:
1. A global VPC with subnets in multiple regions
2. GKE clusters in primary and secondary regions for high availability
3. Proper network configurations for private clusters

## Prerequisites

1. Google Cloud Platform account with billing enabled
2. Terraform installed (version >= 1.0)
3. Google Cloud SDK installed and configured

## Setup Instructions

1. **Initialize the project:**
   ```bash
   cd environments/prod
   terraform init


Review the plan:

bash
terraform plan
Apply the configuration:

bash
terraform apply
Configure kubectl for the clusters:

bash
gcloud container clusters get-credentials <primary-cluster-name> --region us-central1
gcloud container clusters get-credentials <secondary-cluster-name> --region europe-west1