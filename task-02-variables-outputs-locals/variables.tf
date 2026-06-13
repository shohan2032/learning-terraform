variable "environment" {
  type        = string
  description = "The environment for which to deploy the infrastructure (e.g., dev, staging, prod)."
  # default = "dev"
  validation {
    condition     = contains(["dev", "staging", "prod"], var.environment)
    error_message = "The environment must be one of 'dev', 'staging', or 'prod'."
  }
}

variable "region" {
  type        = string
  description = "The AWS region where the infrastructure will be deployed."
  default     = "us-east-1"
}

variable "bucket_suffix" {
  type        = string
  description = "A unique suffix to append to the S3 bucket name to ensure it is globally unique."
  # default = "shohan-tf-learn-256071447259"
}

variable "enable_versioning" {
  type        = bool
  description = "Whether to enable versioning on the S3 bucket."
  default     = true
}