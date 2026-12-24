# Terraform RDS module

A reusable Terraform module that creates either:

- one standard Amazon RDS DB instance when `use_aurora = false`; or
- an Amazon Aurora DB cluster with one writer instance when `use_aurora = true`.

The module creates the networking and parameter-group resources required by the selected database type.

## Requirements

- Terraform >= 1.5.0
- AWS provider `~> 5.0`
- Existing VPC
- Private subnet IDs in at least two Availability Zones
- AWS credentials configured for the account and Region
- Engine version and instance class supported in the selected AWS Region

The module does not create a VPC or subnets. Pass IDs of existing network resources.

## Usage examples

### Standard PostgreSQL RDS

```hcl
module "rds" {
  source = "./modules/rds"

  name           = "app-postgres"
  use_aurora     = false
  engine         = "postgres"
  engine_version = "16.3"
  instance_class = "db.t3.micro"
  multi_az       = false

  database_name   = "appdb"
  master_username = "dbadmin"
  master_password = var.db_password

  vpc_id              = var.vpc_id
  subnet_ids          = var.private_subnet_ids
  allowed_cidr_blocks = ["10.0.0.0/16"]
}
```

### Aurora PostgreSQL

```hcl
module "rds" {
  source = "./modules/rds"

  name           = "app-aurora"
  use_aurora     = true
  engine         = "aurora-postgresql"
  engine_version = "16.1"
  instance_class = "db.t3.medium"

  database_name   = "appdb"
  master_username = "dbadmin"
  master_password = var.db_password

  vpc_id              = var.vpc_id
  subnet_ids          = var.private_subnet_ids
  allowed_cidr_blocks = ["10.0.0.0/16"]
}
```

### Standard MySQL RDS

```hcl
module "rds" {
  source = "./modules/rds"

  name           = "app-mysql"
  use_aurora     = false
  engine         = "mysql"
  engine_version = var.mysql_engine_version
  instance_class = "db.t3.micro"
  multi_az       = false

  database_name   = "appdb"
  master_username = "dbadmin"
  master_password = var.db_password

  vpc_id              = var.vpc_id
  subnet_ids          = var.private_subnet_ids
  allowed_cidr_blocks = ["10.0.0.0/16"]
}
```

### Aurora MySQL

```hcl
module "rds" {
  source = "./modules/rds"

  name           = "app-aurora-mysql"
  use_aurora     = true
  engine         = "aurora-mysql"
  engine_version = var.aurora_mysql_engine_version
  instance_class = "db.t3.medium"

  database_name   = "appdb"
  master_username = "dbadmin"
  master_password = var.db_password

  vpc_id              = var.vpc_id
  subnet_ids          = var.private_subnet_ids
  allowed_cidr_blocks = ["10.0.0.0/16"]
}
```

For MySQL, specify an engine version supported by the selected AWS Region and instance class.

## Passing the database password safely

Declare the password variable in the root module:

```hcl
variable "db_password" {
  description = "Master password for the database."
  type        = string
  sensitive   = true
}
```

In PowerShell:

```powershell
$env:TF_VAR_db_password = "your-strong-password"
terraform init
terraform validate
terraform plan
```

Terraform automatically maps `TF_VAR_db_password` to the `db_password` input variable.

Do not commit passwords, secret `.tfvars` files, or credentials to Git. For shared or production environments, use a secrets manager or CI/CD secret store.

The calling root module must also declare and provide `vpc_id` and `private_subnet_ids`.

## Input variables

| Variable | Type | Default | Description |
|---|---|---|---|
| `name` | `string` | Required | Prefix used to name database and related resources. |
| `use_aurora` | `bool` | `false` | Selects Aurora when true or standard RDS when false. |
| `engine` | `string` | `"postgres"` | Database engine: `postgres`, `mysql`, `aurora-postgresql`, or `aurora-mysql`. |
| `engine_version` | `string` | `"16.3"` | Database engine version supported in the selected Region. Default is PostgreSQL-oriented. |
| `instance_class` | `string` | `"db.t3.micro"` | DB instance class or Aurora writer class. |
| `multi_az` | `bool` | `false` | Enables Multi-AZ for standard RDS. Not used for Aurora. |
| `database_name` | `string` | `"appdb"` | Initial database name. |
| `master_username` | `string` | `"dbadmin"` | Master database username. |
| `master_password` | `string` | Required | Sensitive master password. |
| `port` | `number` | `null` | Optional port; defaults to 5432 for PostgreSQL and 3306 for MySQL. |
| `subnet_ids` | `list(string)` | Required | Subnet IDs for the DB subnet group. |
| `vpc_id` | `string` | Required | VPC ID for the database security group. |
| `allowed_cidr_blocks` | `list(string)` | `[]` | CIDRs allowed to connect to the database port. |
| `allocated_storage` | `number` | `20` | Initial standard RDS storage in GiB. |
| `max_allocated_storage` | `number` | `100` | Standard RDS autoscaling limit in GiB; 0 disables autoscaling. |
| `storage_type` | `string` | `"gp3"` | Storage type for standard RDS. |
| `backup_retention_period` | `number` | `7` | Automated backup retention in days. |
| `skip_final_snapshot` | `bool` | `false` | Whether to skip the final snapshot when deleting standard RDS. |
| `deletion_protection` | `bool` | `true` | Enables database deletion protection. |
| `publicly_accessible` | `bool` | `false` | Controls public network accessibility. |
| `db_parameter_group_family` | `string` | `null` | Optional standard/instance parameter group family override. |
| `cluster_parameter_group_family` | `string` | `null` | Optional Aurora cluster parameter group family override. |
| `tags` | `map(string)` | `{}` | Resource tags. |

## Switching database type and engine

| Database type | `use_aurora` | `engine` |
|---|---:|---|
| Standard PostgreSQL | `false` | `"postgres"` |
| Standard MySQL | `false` | `"mysql"` |
| Aurora PostgreSQL | `true` | `"aurora-postgresql"` |
| Aurora MySQL | `true` | `"aurora-mysql"` |

To change the database engine:

1. Set `use_aurora` to select standard RDS or Aurora.
2. Set `engine` to PostgreSQL or MySQL.
3. Set `engine_version` to a version supported by AWS in your Region.
4. Review the parameter group family if using a custom override.

To resize the database, change `instance_class` to a supported instance class.

The `multi_az` input applies to standard RDS only. Aurora creates one writer instance in this module. Additional reader instances are not created automatically.

**Important:** Changing `use_aurora` changes Terraform resource types and may destroy and recreate database resources. This is not a data migration mechanism. Back up and migrate the database separately before changing database type.

## Outputs

| Output | Description |
|---|---|
| `endpoint` | Standard RDS endpoint or Aurora cluster/writer endpoint. |
| `reader_endpoint` | Aurora reader endpoint; `null` for standard RDS. |
| `port` | Database listener port. |
| `database_name` | Initial database name. |
| `security_group_id` | ID of the database security group. |
| `subnet_group_name` | Name of the DB subnet group. |
| `db_instance_id` | Standard RDS instance identifier; `null` for Aurora. |
| `aurora_cluster_id` | Aurora cluster identifier; `null` for standard RDS. |

Example:

```hcl
output "database_endpoint" {
  description = "Database endpoint."
  value       = module.rds.endpoint
}

output "database_port" {
  description = "Database port."
  value       = module.rds.port
}
```

## Security and cost considerations

- Use private subnets and keep `publicly_accessible = false` unless public access is explicitly required.
- Restrict `allowed_cidr_blocks` to trusted application networks. Avoid `0.0.0.0/0`.
- Never commit passwords or credentials.
- Keep deletion protection enabled for production databases.
- RDS and Aurora are billable AWS services. Check instance, storage, backup, and data-transfer costs before deployment.
- Confirm engine versions, parameter group families, parameter names, and instance classes for the selected AWS Region.

## Validation workflow

Run these commands from the Terraform example/root configuration directory:

```powershell
terraform init
terraform fmt -recursive
terraform validate
terraform plan
```

Review the plan before deployment. `terraform plan` previews proposed changes and does not create AWS resources. Run `terraform apply` only when you intentionally want to provision the database and have reviewed the expected costs and changes.
```