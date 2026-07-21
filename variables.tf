variable "region" {
  description = "AWS Region in which to create the lab resources."
  type        = string
  default     = "ap-south-1"
}

variable "project_name" {
  description = "Short name used in resource names and tags."
  type        = string
  default     = "terraform-learning"

  validation {
    condition     = can(regex("^[a-z0-9-]{3,24}$", var.project_name))
    error_message = "project_name must be 3-24 lowercase letters, numbers, or hyphens."
  }
}

variable "environment" {
  description = "Environment label. Use dev for this learning lab."
  type        = string
  default     = "dev"

  validation {
    condition     = contains(["dev", "test", "staging", "prod"], var.environment)
    error_message = "environment must be dev, test, staging, or prod."
  }
}

variable "create_ec2" {
  description = "Safety switch: set to true only when you are ready for Terraform to create AWS resources."
  type        = bool
  default     = false
}

variable "instance_type" {
  description = "EC2 instance type used when create_ec2 is true. Check current AWS Free Tier eligibility before applying."
  type        = string
  default     = "t3.micro"
}

variable "instance_name" {
  description = "Optional friendly EC2 Name tag. Defaults to <project_name>-server."
  type        = string
  default     = null
  nullable    = true
}

variable "vpc_cidr" {
  description = "CIDR range for the learning VPC."
  type        = string
  default     = "10.0.0.0/16"
}

variable "public_subnet_cidr" {
  description = "CIDR range for the public subnet. Must fit within vpc_cidr."
  type        = string
  default     = "10.0.1.0/24"
}

variable "ssh_ingress_cidr" {
  description = "Your public IP in CIDR notation, for example 203.0.113.10/32. Required only if allow_ssh is true."
  type        = string
  default     = null
  nullable    = true
}

variable "allow_ssh" {
  description = "Whether to open TCP/22 to ssh_ingress_cidr. Keep false unless you need it."
  type        = bool
  default     = false

  validation {
    condition     = !var.allow_ssh || var.ssh_ingress_cidr != null
    error_message = "Set ssh_ingress_cidr when allow_ssh is true."
  }
}
