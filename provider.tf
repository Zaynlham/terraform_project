terraform {
  required_version = ">= 1.7.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }
}

# The provider is the bridge between Terraform and AWS.
# Credentials are intentionally not declared here. Terraform uses the normal
# AWS credential chain instead (AWS CLI profile, environment variables, etc.).
provider "aws" {
  region = var.region

  default_tags {
    tags = local.common_tags
  }
}
