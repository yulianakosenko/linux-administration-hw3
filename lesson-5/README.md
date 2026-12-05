
# Lesson 5 — Infrastructure as Code with Terraform

## Project Overview

This project provisions AWS infrastructure using Terraform and reusable modules.

**AWS Region:** `eu-central-1` (Europe — Frankfurt)

### Infrastructure Components

- S3 bucket for remote Terraform state storage
- S3 bucket versioning and server-side encryption
- DynamoDB table for Terraform state locking
- VPC with CIDR block `10.0.0.0/16`
- 3 public subnets across 3 Availability Zones
- 3 private subnets across 3 Availability Zones
- Internet Gateway
- 3 NAT Gateways with Elastic IP addresses
- Public and private route tables
- Amazon ECR repository
- ECR image scanning on push
- ECR repository access policy

## Project Structure

```text
lesson-5/
├── main.tf
├── backend.tf
├── variables.tf
├── providers.tf
├── versions.tf
├── outputs.tf
├── README.md
├── .terraform.lock.hcl
├── bootstrap/
│   ├── main.tf
│   ├── variables.tf
│   ├── outputs.tf
│   ├── providers.tf
│   └── versions.tf
└── modules/
    ├── s3-backend/
    ├── vpc/
    └── ecr/
```

## Prerequisites

- Terraform >= 1.6.0
- AWS CLI
- An AWS account
- AWS credentials configured locally
- IAM permissions required to create the infrastructure

## Deployment Instructions

### 1. Configure AWS credentials

Configure credentials locally using AWS CLI or another secure authentication method.

Do not commit credentials, access keys, or secret keys to Git.

### 2. Create the Terraform backend resources

The backend resources must be created before configuring the remote backend.

```powershell
cd bootstrap
terraform init -backend=false
terraform validate
terraform plan
terraform apply
```

Save the output values:
- S3 bucket name
- DynamoDB table name
- AWS region

The bootstrap configuration initially uses local Terraform state.

### 3. Configure the remote backend

Update `backend.tf` in the project root with the S3 bucket name returned by the bootstrap configuration.

Example:

```hcl
terraform {
  backend "s3" {
    bucket         = "YOUR_BOOTSTRAP_BUCKET_NAME"
    key            = "lesson-5/terraform.tfstate"
    region         = "eu-central-1"
    encrypt        = true
    dynamodb_table = "terraform-iac-locks"
  }
}
```

Replace the bucket name with the actual output from Bootstrap.

### 4. Initialize the remote backend

Return to the project root:

```powershell
cd ..
terraform init -migrate-state
```

Confirm migration when Terraform asks.

### 5. Validate and deploy infrastructure

```powershell
terraform fmt -recursive
terraform validate
terraform plan
terraform apply
```

Review the execution plan before confirming deployment.

### 6. View infrastructure outputs

```powershell
terraform output
```

Available outputs include:
- VPC ID
- Public subnet IDs
- Private subnet IDs
- Availability Zones
- NAT Gateway IDs
- Internet Gateway ID
- ECR repository name
- ECR repository URL
- ECR repository ARN

## Terraform Modules

### S3 Backend Module

Creates:
- S3 bucket with a unique name
- S3 versioning
- Server-side encryption
- Public access blocking
- DynamoDB table for state locking

### VPC Module

Creates:
- VPC
- 3 public subnets
- 3 private subnets
- Internet Gateway
- 3 NAT Gateways
- Elastic IP addresses
- Public and private route tables
- Route table associations

### ECR Module

Creates:
- ECR repository
- Immutable image tags
- Image scanning on push
- Repository access policy

## Security

- S3 public access is blocked.
- S3 state storage uses server-side encryption.
- S3 versioning is enabled.
- DynamoDB provides state locking.
- AWS credentials must never be committed to the repository.

## Cost Considerations

NAT Gateways and Elastic IP addresses may incur AWS charges.

The VPC module creates one NAT Gateway per Availability Zone for availability and resilience.

Review AWS pricing and remove resources when they are no longer required.

## Cleanup

Destroy application infrastructure first:

```powershell
terraform destroy
```

Before destroying the backend resources, migrate the root Terraform state back to local storage or otherwise safely preserve it.

The S3 backend bucket has a `prevent_destroy` protection. Remove that protection deliberately only when you are ready to delete the backend and have secured the state file.

Then, from the `bootstrap` directory, destroy the backend resources if they are no longer needed.

## Author

Yuliya Kostenko
