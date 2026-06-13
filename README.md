# Learning Terraform (coming from Pulumi)

A task-based curriculum. Each `task-NN-*` folder has a `README.md` with:
1. **Concepts** — the theory, always mapped to the Pulumi equivalent you already know
2. **Task** — what *you* build (Claude reviews, doesn't write it for you)
3. **Check yourself** — questions to confirm understanding

All tasks use AWS and stay within free tier (or cost pennies). Always
`terraform destroy` when a task is done.

## Pulumi → Terraform cheat sheet

| Pulumi | Terraform |
|---|---|
| Program in TS/Python/Go | Configuration in **HCL** (`.tf` files) |
| `pulumi up` | `terraform plan` + `terraform apply` |
| `pulumi destroy` | `terraform destroy` |
| `pulumi preview` | `terraform plan` |
| Stack | Roughly: **state file** + workspace + var file |
| Pulumi Cloud state backend | **Backend** (local by default, S3 for teams) |
| `pulumi config` / `Config` class | **Input variables** (`variable` blocks, `.tfvars`) |
| Stack outputs / `pulumi stack output` | **Outputs** (`output` blocks, `terraform output`) |
| `ComponentResource` | **Module** |
| Loops/conditionals in real code | `count`, `for_each`, `for` expressions, ternaries |
| `getAmi()` / `aws.ec2.getX()` lookups | **Data sources** (`data` blocks) |
| `pulumi import` | `import` block / `terraform import` |
| `dependsOn` | `depends_on` (implicit deps work the same way) |
| Secrets (encrypted in state) | `sensitive = true` (NOT encrypted in state!) |

Biggest mindset shift: Terraform is **declarative configuration, not code**.
No imperative logic, no async/await, no apply-time callbacks. Everything is
resolved from the dependency graph of your declarations.

The full ladder, low → high: default → terraform.tfvars / *.auto.tfvars → -var-file → -var

## Roadmap

- [x] **Task 01 — First apply**: providers, the init/plan/apply/destroy lifecycle, state
- [x] **Task 02 — Variables, outputs, locals**: types, validation, tfvars
- [ ] **Task 03 — References & dependencies**: VPC + subnets + SG, implicit deps, data sources
- [ ] **Task 04 — Loops**: `count`, `for_each`, `for` expressions, `dynamic` blocks
- [ ] **Task 05 — State surgery**: remote S3 backend, `state mv/rm`, `import`, drift
- [ ] **Task 06 — Modules**: write your own, consume from the registry
- [ ] **Task 07 — Environments**: workspaces vs directory-per-env, partial backend config
- [ ] **Task 08 — Capstone**: VPC + ALB + auto-scaled web app, built from your own modules

## Workflow

```
cd task-01-first-apply
# read README.md, write the .tf files yourself
terraform init && terraform plan
# ask Claude to review before you apply if unsure
terraform apply
terraform destroy   # when done
```
