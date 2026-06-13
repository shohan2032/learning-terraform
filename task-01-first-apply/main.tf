# ---------------------------------------------------------------------------
# 1. terraform block: settings for Terraform itself + required providers.
#    Pulumi analogue: the @pulumi/aws dependency in package.json.
# ---------------------------------------------------------------------------
terraform {
  required_version = ">= 1.9"

  required_providers {
    aws = {
      source  = "hashicorp/aws" # where to download the provider from
      version = "~> 6.0"        # "6.x" — allow any 6.minor.patch, but not 7.0
    }
  }
}

# ---------------------------------------------------------------------------
# 2. provider block: how to talk to AWS.
#    Pulumi analogue: aws:region in Pulumi.<stack>.yaml.
#    Credentials are picked up from ~/.aws/credentials automatically — same
#    as Pulumi and the AWS CLI. We do NOT hardcode keys here.
# ---------------------------------------------------------------------------
provider "aws" {
  region = "us-east-1"

  # default_tags applies these tags to every taggable resource this provider
  # creates. A good habit — no Pulumi built-in equivalent (you'd do it manually).
  default_tags {
    tags = {
      Project   = "learning-terraform-task01"
      ManagedBy = "terraform"
    }
  }
}

# ---------------------------------------------------------------------------
# 3. resource block:  resource "<TYPE>" "<LOCAL_NAME>" { ... }
#    Pulumi analogue: new aws.s3.BucketV2("demo", { bucket: "..." })
#
#    "aws_s3_bucket" = the resource TYPE (defined by the provider).
#    "demo"          = the LOCAL_NAME — how YOU refer to it elsewhere in HCL
#                      (aws_s3_bucket.demo). It is NOT the name AWS sees.
#    bucket = "..."  = the actual S3 bucket name AWS sees (globally unique).
# ---------------------------------------------------------------------------
resource "aws_s3_bucket" "demo" {
  bucket = "shohan-tf-learn-256071447259-task01-v2"
}

# A second resource. Modern AWS S3 splits each concern into its own resource
# (versioning, encryption, public-access...) instead of one giant bucket object.
# Note how it points at the bucket above by reference — this is what creates an
# implicit dependency in the graph (Terraform knows to make the bucket first).
resource "aws_s3_bucket_versioning" "demo" {
  bucket = aws_s3_bucket.demo.id # <-- reference, not a hardcoded string

  versioning_configuration {
    status = "Enabled"
  }
}
