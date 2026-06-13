# Task 03 — References, dependencies & data sources

## Concepts

This is the task where Terraform's core model clicks: **you don't order
anything; the dependency graph does.** You'll build a small but real network —
a VPC, a subnet, an internet gateway, a route table, and a security group —
and wire them together by reference.

### Implicit dependencies (the main event)

When resource A's argument references resource B's attribute, Terraform draws
an edge B → A in its graph and creates B first. No ceremony.

```hcl
resource "aws_vpc" "main" {
  cidr_block = "10.0.0.0/16"
}

resource "aws_subnet" "public" {
  vpc_id     = aws_vpc.main.id   # <-- this reference IS the dependency
  cidr_block = "10.0.1.0/24"
}
```

Pulumi analogue: exactly the same — when you pass `vpc.id` into a subnet, the
SDK serializes the dependency. The difference is purely syntactic: HCL
references vs. passing `Output<T>` values around. There's no `await`, no
`.apply()`, no `.then()` — `aws_vpc.main.id` is `(known after apply)` and
Terraform resolves it automatically when it walks the graph.

Visualize it any time with:
```bash
terraform graph | dot -Tsvg > graph.svg   # if you have graphviz; optional
```

### Explicit dependencies — `depends_on` (the escape hatch)

Sometimes A must wait for B but doesn't *reference* any of B's attributes
(e.g. an IAM policy must exist before an instance uses the role, but the
instance config doesn't name the policy). Then you force the edge:

```hcl
resource "aws_instance" "app" {
  # ...
  depends_on = [aws_iam_role_policy.app]   # list of resource addresses
}
```

Pulumi analogue: the `dependsOn` resource option. **Rule of thumb (both
tools): prefer implicit references; reach for `depends_on` only when there's
no attribute to reference.** Overusing it slows applies and hides intent.

### Data sources — `data` blocks (read, don't create)

A `data` block **looks up** something that already exists (or is provider-
computed) instead of creating it. Read-only.

```hcl
# Look up the AZs available in the current region.
data "aws_availability_zones" "available" {
  state = "available"
}

# Look up the latest Amazon Linux 2023 AMI, owned by Amazon.
data "aws_ami" "al2023" {
  most_recent = true
  owners      = ["amazon"]
  filter {
    name   = "name"
    values = ["al2023-ami-*-x86_64"]
  }
}
```

- Reference as `data.<TYPE>.<NAME>.<attr>` — e.g.
  `data.aws_availability_zones.available.names[0]`.
- Pulumi analogue: the `getX()` functions — `aws.getAvailabilityZones()`,
  `aws.ec2.getAmi()`. Same idea, declarative form.
- Data sources are read during `plan` (or `apply`), so they can also create
  implicit dependencies just like resources.

### Resource attributes you'll need
You won't be told every argument — **reading the registry docs is the skill**:
https://registry.terraform.io/providers/hashicorp/aws/latest/docs
Look up: `aws_vpc`, `aws_subnet`, `aws_internet_gateway`, `aws_route_table`,
`aws_route_table_association`, `aws_security_group`,
and the data source `aws_availability_zones`.

## Task

Build a minimal public network. Keep using variables/locals/outputs from Task 02.
In this folder, create the `.tf` files yourself:

1. A **VPC** (`aws_vpc`) with CIDR `10.0.0.0/16`, DNS support + hostnames enabled.
2. A **data source** `aws_availability_zones` to discover AZs in the region.
3. A **public subnet** (`aws_subnet`) in the VPC:
   - CIDR `10.0.1.0/24`
   - `availability_zone` set to the **first** AZ from the data source
   - `map_public_ip_on_launch = true`
4. An **internet gateway** (`aws_internet_gateway`) attached to the VPC.
5. A **route table** (`aws_route_table`) in the VPC with a default route
   (`0.0.0.0/0`) pointing at the internet gateway.
6. A **route table association** (`aws_route_table_association`) linking the
   subnet to the route table.
7. A **security group** (`aws_security_group`) in the VPC that allows:
   - inbound TCP 22 (SSH) and TCP 80 (HTTP) from `0.0.0.0/0`
   - all outbound traffic
   (You can use inline `ingress`/`egress` blocks for now — in Task 04 we'll
   look at the modern separate-rule resources.)
8. Tag everything with a `local.common_tags` map plus a per-resource `Name` tag
   built from a `name_prefix` local (e.g. `"${local.name_prefix}-vpc"`).
9. **Outputs**: `vpc_id`, `public_subnet_id`, `security_group_id`,
   and `availability_zone_used`.

Then run the lifecycle:
```bash
terraform init
terraform plan      # read the ORDER implied — note (known after apply) refs
terraform apply
terraform state list   # see all your resources as addresses
terraform destroy
```

> Cost note: VPC, subnet, IGW, route table, and SG are all **free**. No NAT
> gateway (that one costs money) and no EC2 instance in this task.

## Check yourself
- Which resource gets created first, and *why* did you not have to tell
  Terraform that ordering anywhere?
- You reference `aws_internet_gateway.gw.id` inside the route table's route.
  If you instead hardcoded the IGW id as a string, what would break — and what
  graph edge would silently disappear?
- Give one concrete case where you'd *need* `depends_on` because an implicit
  reference isn't available.
- What's the difference between a `resource "aws_vpc"` block and a
  `data "aws_availability_zones"` block in terms of what Terraform does to your
  AWS account?
- During `destroy`, in what order are these torn down relative to `apply`?
