# Task 02 — Variables, outputs, locals

## Concepts

In Task 01 everything was hardcoded. Now we parameterize. Three new block
types — each maps cleanly to something you know from Pulumi.

### `variable` — inputs (≈ Pulumi config)

```hcl
variable "region" {
  type        = string
  description = "AWS region to deploy into"
  default     = "us-east-1"   # optional. No default => Terraform PROMPTS or errors.
}
```

- Reference it as `var.region`.
- Pulumi analogue: `const cfg = new pulumi.Config(); cfg.require("region")`.
- A variable with **no `default`** is *required* — like `cfg.require()`. With a
  default it's optional — like `cfg.get()`.
- Types: `string`, `number`, `bool`, `list(...)`, `set(...)`, `map(...)`,
  `object({...})`, and `any`. Terraform actually enforces these (more than
  Pulumi config, which is mostly strings).

How values get IN (precedence, lowest → highest):
1. `default` in the block
2. `terraform.tfvars` / `*.auto.tfvars` files (auto-loaded)
3. `-var-file=foo.tfvars` on the CLI
4. `-var="region=eu-central-1"` on the CLI
5. `TF_VAR_region` environment variable

### `validation` and `sensitive`

```hcl
variable "environment" {
  type = string
  validation {
    condition     = contains(["dev", "staging", "prod"], var.environment)
    error_message = "environment must be one of dev, staging, prod."
  }
}

variable "db_password" {
  type      = string
  sensitive = true   # masks it in plan/apply output...
}                    # ...BUT it is still PLAINTEXT in the state file. Big gotcha vs Pulumi.
```

> ⚠️ Pulumi encrypts secrets in state. Terraform's `sensitive = true` only
> hides values from console output — the state file stores them in clear text.
> This is why state must be treated as secret and never committed.

### `locals` — computed/named values (≈ a `const` in your program)

```hcl
locals {
  name_prefix = "${var.environment}-myapp"
  common_tags = {
    Environment = var.environment
    ManagedBy   = "terraform"
  }
}
```

- Reference as `local.name_prefix` (note: `local`, singular, when referencing;
  `locals`, plural, when declaring).
- Use for values derived from variables/resources that you repeat. Pulumi
  analogue: just a local variable in your code.
- `"${...}"` is string interpolation, same idea as JS template literals.

### `output` — outputs (≈ Pulumi stack outputs)

```hcl
output "bucket_arn" {
  value       = aws_s3_bucket.demo.arn
  description = "ARN of the created bucket"
}
```

- Printed after `apply`; query later with `terraform output bucket_arn`.
- Pulumi analogue: `export const bucketArn = bucket.arn`.
- Mark `sensitive = true` to mask it in output.

## Task

Build on a fresh copy of Task 01's bucket — but parameterized. In this folder:

1. `variables.tf` with:
   - `environment` (string, no default, validated to be one of dev/staging/prod)
   - `region` (string, default `us-east-1`)
   - `bucket_suffix` (string, no default) — the unique-ifying part of the name
   - `enable_versioning` (bool, default `true`)
2. `main.tf`:
   - provider using `var.region`
   - a `locals` block building `name_prefix = "${var.environment}-tflearn"` and a
     `common_tags` map
   - the `aws_s3_bucket` named using your locals + `var.bucket_suffix`
     (e.g. bucket = `"${local.name_prefix}-${var.bucket_suffix}"`)
   - the versioning resource, but its `status` should be `"Enabled"` only when
     `var.enable_versioning` is true, else `"Suspended"` (use a ternary:
     `var.enable_versioning ? "Enabled" : "Suspended"`)
   - apply `local.common_tags` to the bucket via its `tags` argument
3. `outputs.tf` exposing `bucket_name`, `bucket_arn`, and `bucket_region`.
4. `terraform.tfvars` setting `environment` and `bucket_suffix`
   (remember: this file is gitignored per your Task 01 .gitignore).
5. Run the lifecycle:
   - `terraform init`
   - `terraform plan` — confirm the bucket name interpolates correctly
   - Try `terraform plan -var="environment=banana"` — watch validation reject it
   - `terraform apply`
   - `terraform output` and `terraform output -raw bucket_arn`
   - `terraform destroy`

## Check yourself
- What happens at `plan` time if you remove the `default` from `region` AND
  don't set it anywhere? What's the Pulumi equivalent of that behavior?
- If you put a real password in a `sensitive` variable and apply, where on disk
  can someone still read it in plaintext?
- Why use a `local` for `common_tags` instead of just repeating the map on each
  resource? (Two reasons — one DRY, one about a single source of truth.)
- What's the precedence if `region` is set in BOTH `terraform.tfvars` and a
  `-var=` flag?
