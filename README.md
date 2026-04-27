# 🌍 Terraform AWS Multi-Environment Infrastructure

<div align="center">

A production-style AWS infrastructure project built with Terraform — using custom modules and workspaces to manage multiple environments from a single codebase.

</div>

---

![Terraform](https://img.shields.io/badge/Terraform-6.42.0-7B42BC)
![AWS](https://img.shields.io/badge/AWS-Provisioned-FF9900)
![Environments](https://img.shields.io/badge/Environments-dev%20%7C%20stg%20%7C%20prd-blue)
![IaC](https://img.shields.io/badge/IaC-Infrastructure%20as%20Code-success)

---

## 🧭 What This Project Does

Instead of writing separate configs per environment, this project uses:

- **Custom Terraform modules** — one definition for EC2, S3, and DynamoDB
- **Terraform workspaces** — isolated state per environment from a single codebase
- **locals with workspace lookup** — environment-specific resource counts driven by `terraform.workspace`

| Environment | EC2 Instances | S3 Buckets | DynamoDB Tables |
|-------------|--------------|------------|-----------------|
| `dev`       | 2            | 1          | 1               |
| `stg`       | 3            | 1          | 1               |
| `prd`       | 4            | 1          | 2               |

---

## 🛠️ Technology Stack

- **IaC Tool:** Terraform (AWS Provider v6.42.0)
- **Cloud Provider:** AWS (us-west-2)
- **Resources:** EC2, S3, DynamoDB, Security Groups, VPC

---

## 📁 Project Structure

```text
terraform-aws-multi-env/
├── main.tf                   # Root module — workspace-aware module calls
├── providers.tf              # AWS provider configuration
├── terraform.tf              # Terraform and provider version constraints
├── terra-automate-key        # SSH private key (not committed to Git)
├── terra-automate-key.pub    # SSH public key
│
└── modules/
    ├── ec2/
    │   ├── main.tf           # EC2 instance, key pair, security group
    │   ├── variables.tf      # Instance type, AMI, count, state, env
    │   └── outputs.tf        # Public IP, public DNS
    │
    ├── s3/
    │   ├── main.tf           # S3 bucket with environment-based naming
    │   ├── variables.tf      # Bucket name, count, env
    │   └── outputs.tf        # Bucket name, ARN, domain name
    │
    └── dynamodb/
        ├── main.tf           # DynamoDB table with LockID hash key
        ├── variables.tf      # Table name, count, env
        └── outputs.tf        # Table name, ARN, ID
```

---

## ⚙️ How It Works

### Workspace-Driven Resource Counts

The root `main.tf` uses a `locals` block to define how many resources each environment needs. No separate config files — just a lookup against the current workspace:

```hcl
locals {
  env = {
    dev = { instance_count = 2, s3_bucket_count = 1, table_count = 1 }
    stg = { instance_count = 3, s3_bucket_count = 1, table_count = 1 }
    prd = { instance_count = 4, s3_bucket_count = 1, table_count = 2 }
  }
  current = lookup(local.env, terraform.workspace, local.env["dev"])
}
```

Switch workspace → resource counts change automatically. No code changes required.

### Environment-Based Resource Naming

Every resource is prefixed with the workspace name:

- `dev-terra-auto-server`
- `stg-terra-auto-server`
- `prd-terra-auto-server`

This prevents naming conflicts when all environments share the same AWS account.

---

## 🚀 Getting Started

### Prerequisites

- Terraform installed (`brew install hashicorp/tap/terraform`)
- AWS CLI configured (`aws configure`)
- SSH key pair generated

```bash
# Generate SSH key pair
ssh-keygen -t rsa -b 2048 -f terra-automate-key
```

### Clone the Repository

```bash
git clone https://github.com/pallavi2398/Terraform-AWS-Multi-Env.git
cd terraform-aws-multi-env
```

### Initialize Terraform

```bash
terraform init
```

---

## 🌐 Deploy an Environment

### Step 1 — Create and select a workspace

```bash
# Create workspaces
terraform workspace new dev
terraform workspace new stg
terraform workspace new prd

# Select the environment you want to deploy
terraform workspace select dev
```

### Step 2 — Preview the changes

```bash
terraform plan
```

### Step 3 — Apply

```bash
terraform apply
```

### Step 4 — Verify outputs

```bash
terraform output
```

### Step 5 — Destroy when done

```bash
terraform destroy
```

---

## 🔁 Switching Environments

```bash
# Check current workspace
terraform workspace show

# List all workspaces
terraform workspace list

# Switch to staging
terraform workspace select stg
terraform plan
terraform apply

# Switch to production
terraform workspace select prd
terraform plan
terraform apply
```

Each workspace maintains its own isolated state. Deploying to `prd` has no effect on `dev`.

---

## 📦 Modules

### `modules/ec2`

Creates EC2 instances with an SSH key pair and security group inside the default VPC.

| Variable | Description | Default |
|----------|-------------|---------|
| `ec2_instance_name` | Instance name tag | `terra-auto-server` |
| `ec2_ami_id` | AMI ID | `ami-0d76b909de1a0595d` |
| `ec2_instance_type` | Instance type | `t3.micro` |
| `ec2_volume_size` | Root EBS volume size (GB) | `8` |
| `ec2_instance_state` | Desired instance state | `running` |
| `ec2_instance_count` | Number of instances to create | `1` |
| `env` | Environment name (from workspace) | `dev` |

**Outputs:** `ec2_public_ip`, `ec2_public_dns`

**Security group rules:**
- Inbound: SSH (port 22), HTTP (port 80) from VPC CIDR
- Outbound: all traffic allowed

---

### `modules/s3`

Creates S3 buckets with environment-prefixed naming.

| Variable | Description | Default |
|----------|-------------|---------|
| `s3_bucket_name` | Base bucket name | `pallavi-bucket` |
| `bucket_count` | Number of buckets to create | required |
| `env` | Environment name (from workspace) | `dev` |

**Outputs:** `s3_bucket_name`, `s3_bucket_arn`, `s3_bucket_domain_name`

**Naming pattern:** `<env>-<bucket_name>-<index>`
Example: `dev-pallavi-bucket-1`

---

### `modules/dynamodb`

Creates DynamoDB tables configured for Terraform state locking (LockID hash key).

| Variable | Description | Default |
|----------|-------------|---------|
| `dynamodb_table_name` | Base table name | `my-dynamodb-table` |
| `dynamodb_count` | Number of tables to create | required |
| `env` | Environment name (from workspace) | `dev` |

**Outputs:** `dynamodb_table_name`, `dynamodb_table_arn`, `dynamodb_table_id`

**Billing mode:** PAY_PER_REQUEST (no capacity planning needed)
**Naming pattern:** `<env>-<table_name>-<index>`
Example: `prd-my-dynamodb-table-1`

---

## 🔐 Security Notes

The following files are excluded from version control via `.gitignore`:

```text
.terraform/
*.tfstate
*.tfstate.backup
*.tfvars
terra-automate-key
terra-automate-key.pub
.terraform.lock.hcl
```

> ⚠️ Never commit your SSH private key, state files, or any file containing secrets to Git.

---

## 🧠 Key Learnings

| Concept | Where It Appears |
|---------|-----------------|
| Custom modules | `modules/ec2`, `modules/s3`, `modules/dynamodb` |
| Workspace isolation | `terraform workspace new/select` |
| Workspace-aware locals | `lookup(local.env, terraform.workspace)` |
| Count-based resources | `count = var.ec2_instance_count` |
| Environment-based naming | `"${var.env}-${var.ec2_instance_name}"` |
| Variable defaults | All module `variables.tf` files |
| Resource outputs | All module `outputs.tf` files |

---

## 🚀 Future Improvements

- Remote S3 backend with DynamoDB state locking
- Custom VPC instead of default VPC
- IAM roles and instance profiles for EC2
- S3 bucket versioning and lifecycle policies
- Separate `tfvars` files per environment

---

## 🙌 Acknowledgment

Built as part of the **#90DaysOfDevOps** challenge — TerraWeek module.

---

**Author**<br>
Pallavi Agarwal<br>
Aspiring DevOps Engineer