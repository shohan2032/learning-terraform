terraform {
  required_version = ">=1.9"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }
}

provider "aws" {
  region = var.region
  default_tags {
    tags = {
      Project   = "learning-terraform"
      ManagedBy = "terraform"
    }
  }
}

locals {
  name_prefix = "${var.environment}-tflearn"
  common_tags = {
    Environment = var.environment
  }
}

resource "aws_s3_bucket" "demo" {
  bucket = "${local.name_prefix}-${var.bucket_suffix}"
  tags   = local.common_tags
}

resource "aws_s3_bucket_versioning" "demo" {
  bucket = aws_s3_bucket.demo.id

  versioning_configuration {
    status = var.enable_versioning ? "Enabled" : "Suspended"
  }
}
