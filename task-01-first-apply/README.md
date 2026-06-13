# Task 01 — First apply

## Concepts

### HCL files
A Terraform "program" is just every `*.tf` file in one directory, merged.
File names don't matter (conventions: `main.tf`, `variables.tf`, `outputs.tf`).
There's no entry point — unlike Pulumi's `index.ts`, nothing "runs top to bottom".
Terraform reads all blocks, builds a dependency graph, and walks it.

### The three block types you need today

```hcl
# 1. Settings for terraform itself + which providers (and versions) you need.
#    Pulumi equivalent: package.json dependency on @pulumi/aws.
terraform {
  required_version = ">= 1.9"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"        # ~> means "6.x, any minor/patch"
    }
  }
}

# 2. Provider configuration.
#    Pulumi equivalent: aws:region in Pulumi.<stack>.yaml, or new aws.Provider(...).
provider "aws" {
  region = "ap-southeast-1"     # pick your region

  default_tags {                # tags applied to EVERY resource — nice habit
    tags = { Project = "learning-terraform" }
  }
}

# 3. A resource: resource "<TYPE>" "<LOCAL_NAME>" { ... }
#    Pulumi: new aws.s3.BucketV2("my-bucket", {...})
#    The LOCAL_NAME is like Pulumi's first constructor arg — it's how YOU
#    refer to it (aws_s3_bucket.demo), it is not the AWS-side name.
resource "aws_s3_bucket" "demo" {
  bucket = "some-globally-unique-name"
}
```

### The lifecycle

| Command | What it does | Pulumi |
|---|---|---|
| `terraform init` | Downloads providers into `.terraform/`, writes `.terraform.lock.hcl` | `npm install`, roughly |
| `terraform plan` | Diffs config vs state vs reality, shows what would change | `pulumi preview` |
| `terraform apply` | plan + asks "yes?" + executes | `pulumi up` |
| `terraform destroy` | deletes everything in state | `pulumi destroy` |
| `terraform fmt` | formats your HCL | — |
| `terraform validate` | static checks | — |

### State
After apply you'll find `terraform.tfstate` — a JSON map from your resource
addresses (`aws_s3_bucket.demo`) to real AWS IDs. This is the same job
Pulumi Cloud does for you invisibly. Local state is the default; we'll move
it to S3 in Task 05. **Never edit it by hand, never commit it** (it can
contain secrets in plain text — unlike Pulumi, nothing in it is encrypted).

## Task

In this directory:

1. Write `main.tf` containing:
   - the `terraform` block pinning aws provider `~> 6.0`
   - a `provider "aws"` block with your region and a `default_tags` block
   - one `aws_s3_bucket` resource (bucket names are globally unique —
     prefix with your name)
   - an `aws_s3_bucket_versioning` resource for that bucket — you'll have to
     look this one up: https://registry.terraform.io/providers/hashicorp/aws/latest/docs
     (reading provider docs is 50% of real Terraform work; note how it
     references the bucket: `bucket = aws_s3_bucket.demo.id`)
2. Run `terraform init` — then look inside `.terraform/` and `.terraform.lock.hcl`.
3. Run `terraform fmt` and `terraform validate`.
4. Run `terraform plan` — read every line of the output. `+` = create.
5. Run `terraform apply`.
6. Open `terraform.tfstate` and find your bucket's ARN in it.
7. Now change the bucket's AWS name in `main.tf` and run `terraform plan`
   **without applying**. What does it say it will do? Why? (This is the
   most important question of the task.)
8. Run `terraform destroy`.
9. Add a `.gitignore` (what should be ignored? decide, then ask Claude to review).

## Check yourself
- What's the difference between the resource's local name and `bucket = ...`?
- Why did step 7 plan a replace instead of an update?
- What would happen if you deleted `terraform.tfstate` and ran `apply` again?
