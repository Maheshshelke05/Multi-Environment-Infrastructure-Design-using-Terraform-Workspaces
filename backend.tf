terraform {
  required_version = ">= 1.0"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = ">= 4.0"
    }
  }

  # Using local backend for testing
  # For production, configure S3 backend with actual bucket name
}
