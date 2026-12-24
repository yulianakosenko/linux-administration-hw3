output "vpc_id" {
  description = "ID of the created VPC"
  value       = module.vpc.vpc_id
}

output "vpc_cidr" {
  description = "CIDR block of the VPC"
  value       = module.vpc.vpc_cidr
}

output "public_subnet_ids" {
  description = "IDs of public subnets"
  value       = module.vpc.public_subnet_ids
}

output "private_subnet_ids" {
  description = "IDs of private subnets"
  value       = module.vpc.private_subnet_ids
}

output "ecr_repository_url" {
  description = "ECR repository URL"
  value       = module.ecr.repository_url
}

output "ecr_repository_name" {
  description = "ECR repository name"
  value       = module.ecr.repository_name
}

output "eks_cluster_name" {
  description = "EKS cluster name"
  value       = module.eks.cluster_name
}

output "eks_cluster_endpoint" {
  description = "EKS cluster endpoint"
  value       = module.eks.cluster_endpoint
}

output "eks_node_group_name" {
  description = "EKS managed node group name"
  value       = module.eks.node_group_name
}

output "jenkins_kaniko_role_arn" {
  description = "IAM role ARN for Jenkins Kaniko ECR push"
  value       = aws_iam_role.jenkins_kaniko.arn
}

output "db_endpoint" {
  description = "RDS database endpoint."
  value       = module.rds.endpoint
}

output "db_port" {
  description = "RDS database port."
  value       = module.rds.port
}

output "db_security_group_id" {
  description = "RDS security group ID."
  value       = module.rds.security_group_id
}

output "db_instance_id" {
  description = "RDS instance ID; null when using Aurora."
  value       = module.rds.db_instance_id
}

output "aurora_cluster_id" {
  description = "Aurora cluster ID; null when using standard RDS."
  value       = module.rds.aurora_cluster_id
}
