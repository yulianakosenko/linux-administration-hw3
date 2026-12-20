# Terraform RDS module

Creates either one standard Amazon RDS instance or an Aurora cluster with one writer instance. Both modes create a DB subnet group and security group. Standard RDS gets a DB parameter group; Aurora gets a cluster parameter group and an instance DB parameter group.

## Requirements

- Terraform >= 1.5
- AWS provider >= 5.0
- Existing VPC and at least two private subnet IDs in different Availability Zones
- AWS credentials configured outside the module

## Usage: standard PostgreSQL

```hcl
module "rds" {
  source = "./modules/rds"
  name = "app-postgres"
  use_aurora = false
  engine = "postgres"
  engine_version = "16.3"
  instance_class = "db.t3.micro"
  multi_az = false
  database_name = "appdb"
  master_username = "dbadmin"
  master_password = var.db_password
  vpc_id = var.vpc_id
  subnet_ids = var.private_subnet_ids
  allowed_cidr_blocks = ["10.0.0.0/16"]
}
```

## Usage: Aurora PostgreSQL

```hcl
module "rds" {
  source = "./modules/rds"
  name = "app-aurora"
  use_aurora = true
  engine = "aurora-postgresql"
  engine_version = "16.1"
  instance_class = "db.t3.medium"
  database_name = "appdb"
  master_username = "dbadmin"
  master_password = var.db_password
  vpc_id = var.vpc_id
  subnet_ids = var.private_subnet_ids
  allowed_cidr_blocks = ["10.0.0.0/16"]
}
```

## Variables

| Variable | Type | Default | Description |
|---|---|---|---|
| `name` | string | required | Resource name prefix. |
| `use_aurora` | bool | false | Select Aurora or standard RDS. |
| `engine` | string | postgres | `postgres`, `mysql`, `aurora-postgresql`, `aurora-mysql`. |
| `engine_version` | string | 16.3 | Engine version supported in the AWS region. |
| `instance_class` | string | db.t3.micro | DB instance class / Aurora writer class. |
| `multi_az` | bool | false | Multi-AZ for standard RDS; ignored for Aurora. |
| `database_name` | string | appdb | Initial database name. |
| `master_username` | string | dbadmin | Master username. |
| `master_password` | string | required | Sensitive password; use TF_VAR or secret manager. |
| `port` | number | null | Optional port; defaults to 5432 PostgreSQL / 3306 MySQL. |
| `subnet_ids` | list(string) | required | Private subnet IDs in multiple AZs. |
| `vpc_id` | string | required | VPC for DB security group. |
| `allowed_cidr_blocks` | list(string) | [] | CIDRs permitted to connect to DB port. |
| `allocated_storage` | number | 20 | Standard RDS allocated storage (GiB). |
| `max_allocated_storage` | number | 100 | Standard RDS autoscaling limit; 0 disables. |
| `storage_type` | string | gp3 | Standard RDS storage type. |
| `backup_retention_period` | number | 7 | Automated backup retention days. |
| `skip_final_snapshot` | bool | false | Skip final snapshot on deletion. |
| `deletion_protection` | bool | true | Enable deletion protection. |
| `publicly_accessible` | bool | false | Public network accessibility. |
| `db_parameter_group_family` | string | null | Override derived DB parameter family. |
| `cluster_parameter_group_family` | string | null | Override derived Aurora parameter family. |
| `tags` | map(string) | {} | Resource tags. |

## Switching engine and database type

- Standard PostgreSQL: `use_aurora = false`, `engine = "postgres"`.
- Standard MySQL: `use_aurora = false`, `engine = "mysql"` and a compatible MySQL version.
- Aurora PostgreSQL: `use_aurora = true`, `engine = "aurora-postgresql"` (or `postgres`).
- Aurora MySQL: `use_aurora = true`, `engine = "aurora-mysql"` (or `mysql`).

Change `instance_class` for compute sizing. `multi_az` is only used by standard RDS. Aurora creates one writer; add more `aws_rds_cluster_instance` resources if readers are needed.

Parameter group family names are derived from engine and version. If AWS expects another family, set the corresponding family variable explicitly. Confirm engine versions, parameter names, instance classes and family compatibility for the selected AWS region before applying.

## Security and cost

Never commit passwords or secret tfvars. Keep the DB in private subnets, set `publicly_accessible = false`, and restrict ingress to application networks. For production, retain deletion protection and final snapshots. Switching `use_aurora` changes resource types and can destroy/recreate the database: back up data first.

Run `terraform init`, `terraform fmt -recursive`, `terraform validate`, and `terraform plan` in an example directory. `plan` does not create resources. RDS and Aurora are billable while running; apply only when intended and destroy test resources afterwards.
