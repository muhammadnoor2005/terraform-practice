# Terraform AWS Infrastructure — Tiered Architecture Practice

A progressive, hands-on Terraform project that provisions AWS infrastructure across **two distinct tiers of complexity**. It was built as a structured learning path: Tier 1 introduces single-instance provisioning, while Tier 2 graduates to a production-grade, modular three-tier architecture with networking, auto-scaling compute, and a managed database — all backed by remote state.

---

## Table of Contents

- [Why This Project Exists](#why-this-project-exists)
- [Architecture Overview](#architecture-overview)
  - [Tier 1 — Single-Instance Web Server](#tier-1--single-instance-web-server)
  - [Tier 2 — Modular Three-Tier Architecture](#tier-2--modular-three-tier-architecture)
- [Repository Structure](#repository-structure)
- [Prerequisites](#prerequisites)
- [Getting Started](#getting-started)
  - [Running Tier 1](#running-tier-1)
  - [Running Tier 2](#running-tier-2)
- [Key Technical Decisions](#key-technical-decisions)
- [Potential Improvements](#potential-improvements)
- [License](#license)

---

## Why This Project Exists

Infrastructure-as-Code (IaC) is a foundational skill for modern DevOps and cloud engineering. This project exists to:

1. **Learn Terraform incrementally** — starting from the simplest possible deployment and scaling up to a realistic, multi-module architecture.
2. **Practice real AWS patterns** — VPCs with public/private subnets, NAT gateways, ALBs, Auto Scaling Groups, and RDS instances.
3. **Demonstrate best practices** — remote state management with S3, environment-based variable files, modular code organization, and sensitive variable handling.
4. **Serve as a reference** — a reusable template that can be forked and adapted for actual workloads.

---

## Architecture Overview

### Tier 1 — Single-Instance Web Server

A minimal deployment: one EC2 instance with an Elastic IP, protected by a security group.

```
┌──────────────────────────────────────────────────────┐
│                     AWS Cloud                        │
│                                                      │
│   ┌──────────────────────────────────────────────┐   │
│   │        Default VPC (us-east-1)               │   │
│   │                                              │   │
│   │   ┌──────────────────────────────────────┐   │   │
│   │   │         Security Group               │   │   │
│   │   │    (SSH:22, HTTP:80, HTTPS:443)       │   │   │
│   │   │                                      │   │   │
│   │   │   ┌──────────────────────────────┐   │   │   │
│   │   │   │   EC2 Instance (t3.micro)    │   │   │   │
│   │   │   │   Ubuntu 22.04 (Jammy)       │   │   │   │
│   │   │   └──────────┬───────────────────┘   │   │   │
│   │   │              │                       │   │   │
│   │   └──────────────┼───────────────────────┘   │   │
│   │                  │                           │   │
│   └──────────────────┼───────────────────────────┘   │
│                      │                               │
│              ┌───────┴───────┐                       │
│              │  Elastic IP   │ ◄── Public Access     │
│              └───────────────┘                       │
└──────────────────────────────────────────────────────┘
```

**Resources created:**
- `aws_ami` data source — latest Ubuntu 22.04 AMI
- `aws_security_group` — allows SSH, HTTP, and HTTPS inbound
- `aws_instance` — the EC2 web server
- `aws_eip` + `aws_eip_association` — static public IP

---

### Tier 2 — Modular Three-Tier Architecture

A production-style setup with isolated networking, load-balanced auto-scaling compute in private subnets, and a managed PostgreSQL database — all wired together through Terraform modules.

```
┌──────────────────────────────────────────────────────────────────────────┐
│                              AWS Cloud                                   │
│                                                                          │
│  ┌────────────────────────────────────────────────────────────────────┐  │
│  │                      VPC (10.0.0.0/16)                            │  │
│  │                                                                    │  │
│  │  ┌──── Public Subnets ────────────────────────────────────────┐   │  │
│  │  │                                                            │   │  │
│  │  │   ┌─────────────────────┐     ┌─────────────────────┐     │   │  │
│  │  │   │  10.0.1.0/24        │     │  10.0.2.0/24        │     │   │  │
│  │  │   │  (us-east-1a)       │     │  (us-east-1b)       │     │   │  │
│  │  │   └─────────────────────┘     └─────────────────────┘     │   │  │
│  │  │             │                           │                  │   │  │
│  │  │   ┌─────────┴───────────────────────────┴──────────┐      │   │  │
│  │  │   │     Application Load Balancer (HTTP:80)        │      │   │  │
│  │  │   └────────────────────┬───────────────────────────┘      │   │  │
│  │  │                        │                                   │   │  │
│  │  │              ┌─────────┴─────────┐                        │   │  │
│  │  │              │    NAT Gateway     │                        │   │  │
│  │  │              └─────────┬─────────┘                        │   │  │
│  │  └────────────────────────┼──────────────────────────────────┘   │  │
│  │                           │                                      │  │
│  │  ┌──── Private Subnets ───┼──────────────────────────────────┐   │  │
│  │  │                        │                                   │   │  │
│  │  │   ┌─────────────────────┐     ┌─────────────────────┐     │   │  │
│  │  │   │  10.0.11.0/24       │     │  10.0.12.0/24       │     │   │  │
│  │  │   │  (us-east-1a)       │     │  (us-east-1b)       │     │   │  │
│  │  │   └──────────┬──────────┘     └──────────┬──────────┘     │   │  │
│  │  │              │                           │                 │   │  │
│  │  │   ┌──────────┴───────────────────────────┴──────────┐     │   │  │
│  │  │   │         Auto Scaling Group (1 – 2 instances)    │     │   │  │
│  │  │   │      ┌──────────┐          ┌──────────┐         │     │   │  │
│  │  │   │      │  EC2     │          │  EC2     │         │     │   │  │
│  │  │   │      │  (nginx) │          │  (nginx) │         │     │   │  │
│  │  │   │      └──────────┘          └──────────┘         │     │   │  │
│  │  │   └─────────────────────────────────────────────────┘     │   │  │
│  │  │                        │                                   │   │  │
│  │  │   ┌────────────────────┴────────────────────────────┐     │   │  │
│  │  │   │          RDS PostgreSQL 18 (Single-AZ)          │     │   │  │
│  │  │   │         (db.t3.micro / db.t3.small)             │     │   │  │
│  │  │   └─────────────────────────────────────────────────┘     │   │  │
│  │  │                                                            │   │  │
│  │  └────────────────────────────────────────────────────────────┘   │  │
│  │                                                                    │  │
│  └────────────────────────────────────────────────────────────────────┘  │
│                                                                          │
│  ┌─── Remote State ──────────────────────────────────────────────────┐  │
│  │  S3 Bucket (versioned) ─► dev/terraform.tfstate                   │  │
│  │                         ─► prod/terraform.tfstate                  │  │
│  │  Native S3 lock file (use_lockfile = true)                        │  │
│  └───────────────────────────────────────────────────────────────────┘  │
└──────────────────────────────────────────────────────────────────────────┘
```

**Resources created (per environment):**

| Module      | Resources                                                                                           |
| ----------- | --------------------------------------------------------------------------------------------------- |
| **VPC**     | VPC, Internet Gateway, 2 Public Subnets, 2 Private Subnets, NAT Gateway + EIP, Route Tables         |
| **Compute** | ALB, ALB Listener, Target Group, Launch Template (nginx), ASG, ALB Security Group, App Security Group |
| **Database**| DB Subnet Group, DB Security Group (port 5432, app-only), RDS PostgreSQL instance                    |

---

## Repository Structure

```
terrafrom-practice/
├── .gitignore
├── README.md
│
├── terraform-tier1/               # Tier 1 — Simple single-instance deployment
│   ├── main.tf                    # EC2, Security Group, EIP
│   ├── providers.tf               # AWS provider ~> 5.0
│   ├── variables.tf               # region, instance_type, key_name, ssh_cidr
│   ├── outputs.tf                 # public_ip, instance_id
│   └── .terraform.lock.hcl
│
└── terraform-tier2/               # Tier 2 — Modular three-tier architecture
    ├── main.tf                    # Root composition (calls vpc, compute, database)
    ├── provider.tf                # AWS provider ~> 5.0
    ├── variables.tf               # All root-level variables
    ├── outputs.tf                 # alb_dns_name, db_endpoint
    ├── backend.tf                 # S3 backend (configured at init-time)
    ├── .terraform.lock.hcl
    │
    ├── bootstrap/                 # One-time remote-state infrastructure
    │   └── main.tf                # S3 bucket + versioning for state files
    │
    ├── environments/              # Per-environment configuration
    │   ├── dev.tfvars             # Dev variable values
    │   ├── dev-backend.hcl        # Dev S3 backend config
    │   ├── prod.tfvars            # Prod variable values
    │   └── prod-backend.hcl       # Prod S3 backend config
    │
    └── modules/                   # Reusable infrastructure modules
        ├── vpc/                   # Networking (VPC, subnets, NAT, routing)
        │   ├── main.tf
        │   ├── variables.tf
        │   └── outputs.tf
        ├── compute/               # ALB + ASG + Launch Template
        │   ├── main.tf
        │   ├── variables.tf
        │   └── outputs.tf
        └── database/              # RDS PostgreSQL + security
            ├── main.tf
            ├── variables.tf
            └── outputs.tf
```

---

## Prerequisites

| Requirement          | Minimum Version | Notes                                           |
| -------------------- | --------------- | ----------------------------------------------- |
| **Terraform CLI**    | `>= 1.0`       | Uses `hashicorp/aws` provider `~> 5.0`          |
| **AWS CLI**          | `>= 2.x`       | For credential configuration                    |
| **AWS Account**      | —               | With permissions for EC2, VPC, RDS, S3, ELB      |
| **EC2 Key Pair**     | —               | Required for Tier 1 SSH access                   |

Configure your AWS credentials before running any commands:

```bash
aws configure
# or export environment variables:
export AWS_ACCESS_KEY_ID="..."
export AWS_SECRET_ACCESS_KEY="..."
export AWS_DEFAULT_REGION="us-east-1"
```

---

## Getting Started

### Running Tier 1

Tier 1 provisions a single EC2 instance with a static IP. Ideal for getting familiar with Terraform basics.

```bash
# 1. Navigate to tier 1
cd terraform-tier1

# 2. Initialize the working directory
terraform init

# 3. Create a variables file (or pass them inline)
cat > terraform.tfvars <<EOF
key_name         = "your-ec2-keypair-name"
allowed_ssh_cidr = "YOUR_IP/32"          # restrict SSH to your IP
instance_type    = "t3.micro"            # optional, defaults to t3.micro
region           = "us-east-1"           # optional, defaults to us-east-1
EOF

# 4. Preview the execution plan
terraform plan

# 5. Apply the configuration
terraform apply

# 6. Get the public IP
terraform output public_ip
```

**Tear down:**

```bash
terraform destroy
```

---

### Running Tier 2

Tier 2 requires a one-time bootstrap step to create the S3 bucket for remote state, followed by environment-specific deployments.

#### Step 1 — Bootstrap Remote State

```bash
cd terraform-tier2/bootstrap

terraform init
terraform apply
```

This creates a **versioned S3 bucket** that will store state files for both dev and prod.

#### Step 2 — Deploy an Environment

```bash
cd terraform-tier2

# Initialize with the target environment's backend
terraform init -backend-config=environments/dev-backend.hcl

# Plan using environment-specific variables
terraform plan -var-file=environments/dev.tfvars -var="db_password=YOUR_SECURE_PASSWORD"

# Apply
terraform apply -var-file=environments/dev.tfvars -var="db_password=YOUR_SECURE_PASSWORD"
```

> **Important:** The `db_password` variable is marked `sensitive` and is intentionally excluded from `.tfvars` files. Always pass it at runtime via `-var`, an environment variable (`TF_VAR_db_password`), or a secrets manager.

#### Step 3 — Switch to Production

To deploy production, re-initialize with the prod backend and use the prod variable file:

```bash
# Re-initialize for prod (you may need to use -reconfigure)
terraform init -backend-config=environments/prod-backend.hcl -reconfigure

terraform plan  -var-file=environments/prod.tfvars -var="db_password=YOUR_SECURE_PASSWORD"
terraform apply -var-file=environments/prod.tfvars -var="db_password=YOUR_SECURE_PASSWORD"
```

#### Step 4 — Access the Application

```bash
# Retrieve the ALB DNS name
terraform output alb_dns_name

# Open in browser
curl http://$(terraform output -raw alb_dns_name)
# → "Hello from dev" or "Hello from prod"
```

**Tear down an environment:**

```bash
terraform destroy -var-file=environments/dev.tfvars -var="db_password=ANY_VALUE"
```

---

## Key Technical Decisions

| Decision                                 | Rationale                                                                                                                                                                                                                       |
| ---------------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| **Two-tier project layout**              | Provides a clear learning progression. Tier 1 keeps things flat and simple; Tier 2 introduces modules, remote state, and multi-environment patterns without overwhelming a newcomer.                                              |
| **Modules for VPC / Compute / Database** | Encapsulates logical layers behind clean interfaces. Each module owns its own security groups and resources, reducing blast radius and making individual layers independently testable.                                            |
| **S3 backend with `use_lockfile`**       | Enables safe team collaboration. S3 stores state remotely, versioning protects against accidental corruption, and native S3 lock files (instead of DynamoDB) prevent concurrent writes — a simpler, cost-effective locking approach.|
| **Separate backend `.hcl` files**        | The `backend "s3" {}` block is kept empty; configuration is injected at `terraform init` time via `-backend-config`. This allows the same root module to target dev or prod without code changes.                                 |
| **Private subnets for compute & DB**     | Application servers and the database never receive public IPs. Only the ALB sits in public subnets. This follows the principle of least privilege for network exposure.                                                           |
| **NAT Gateway for outbound access**      | Instances in private subnets need outbound internet (e.g., `apt-get update`). A single NAT Gateway in a public subnet provides this while keeping inbound traffic blocked.                                                       |
| **Security group chaining**              | The app SG only allows traffic from the ALB SG; the DB SG only allows traffic from the app SG. This creates a layered firewall where each tier trusts only its immediate upstream.                                               |
| **`prevent_destroy = true` on S3**       | The state bucket is protected from accidental deletion — losing your state file would orphan all managed resources.                                                                                                              |
| **`sensitive = true` on `db_password`**  | Terraform redacts this value from CLI output and plan logs, preventing accidental credential leakage in CI/CD logs or screen shares.                                                                                             |
| **Ubuntu 22.04 Jammy AMI data source**   | Uses a `data` lookup against Canonical's owner ID to always fetch the latest patched AMI, avoiding hardcoded AMI IDs that become stale across regions and time.                                                                  |

---

## Potential Improvements

The following enhancements would bring this project closer to production readiness:

### Security
- **HTTPS/TLS termination** — Add an ACM certificate and HTTPS listener on the ALB (port 443) to encrypt traffic in transit.
- **AWS Secrets Manager integration** — Fetch `db_password` from Secrets Manager instead of passing it as a CLI variable.
- **IAM instance profile** — Attach a least-privilege IAM role to EC2 instances instead of relying on open egress for all outbound.

### High Availability
- **Multi-AZ RDS** — Enable `multi_az = true` on the database for automatic failover.
- **Multi-NAT Gateway** — Deploy one NAT Gateway per AZ to eliminate a single point of failure in outbound routing.
- **Cross-region replication** — Add an S3 replication rule for the state bucket for disaster recovery.

### CI/CD & Automation
- **GitHub Actions pipeline** — Automate `terraform plan` on pull requests and `terraform apply` on merge to `main`.
- **`tflint` and `checkov`** — Add static analysis for Terraform best practices and security scanning.
- **Terratest** — Write Go-based integration tests to validate infrastructure after apply.

### Code Quality
- **Terragrunt** — Reduce root-module boilerplate and manage environment differences more cleanly.
- **Variable validation blocks** — Add `validation {}` rules to variables (e.g., enforce CIDR format, minimum password length).
- **Tagging strategy** — Implement a consistent tagging module for cost allocation, ownership, and environment tracking.

### Observability
- **CloudWatch alarms** — Monitor ALB 5xx rates, ASG scaling events, and RDS CPU/storage.
- **VPC Flow Logs** — Enable flow logs for network traffic auditing and troubleshooting.
- **Access logging** — Enable ALB access logs to S3 for request-level visibility.

---

## License

This project is provided for educational and practice purposes. Use at your own discretion.
