resource "random_password" "database" {
  length           = 24
  special          = true
  override_special = "!#$%&*()-_=+[]{}<>:?"
}

resource "random_password" "environment" {
  for_each = toset(["dev", "qa", "prod"])

  length           = 24
  special          = true
  override_special = "!#$%&*()-_=+[]{}<>:?"
}

module "networking" {
  source = "../../modules/networking"

  project_name       = var.project_name
  vpc_cidr           = var.vpc_cidr
  availability_zones = var.availability_zones

  public_subnet_cidrs = [
    "10.0.1.0/24",
    "10.0.2.0/24"
  ]

  private_subnet_cidrs = [
    "10.0.11.0/24",
    "10.0.12.0/24"
  ]

  database_subnet_cidrs = [
    "10.0.21.0/24",
    "10.0.22.0/24"
  ]

  enable_nat_gateway = true
}

module "security" {
  source = "../../modules/security"

  project_name = var.project_name
  vpc_id       = module.networking.vpc_id
}

module "eks" {
  source = "../../modules/eks"

  project_name                = var.project_name
  cluster_version             = var.eks_cluster_version
  private_subnet_ids          = module.networking.private_subnet_ids
  node_instance_types         = var.eks_node_instance_types
  node_desired_size           = var.eks_node_desired_size
  node_min_size               = var.eks_node_min_size
  node_max_size               = var.eks_node_max_size
  node_security_group_id      = module.security.eks_nodes_security_group_id
  cluster_public_access_cidrs = var.cluster_public_access_cidrs
}

module "ecr" {
  source = "../../modules/ecr"

  project_name = var.project_name
}

module "rds" {
  source = "../../modules/rds"

  project_name               = var.project_name
  database_subnet_ids        = module.networking.database_subnet_ids
  database_security_group_id = module.security.database_security_group_id
  master_username            = "dbadmin"
  master_password            = random_password.database.result
  instance_class             = "db.t4g.medium"
  allocated_storage          = 20
  backup_retention_period    = 7
  deletion_protection        = true
}

module "secrets" {
  source = "../../modules/secrets"

  project_name = var.project_name

  secret_values = {
    master = jsonencode({
      username = "dbadmin"
      password = random_password.database.result
      database = "enterprise_app"
      host     = module.rds.db_address
      port     = 3306
    })

    dev = jsonencode({
      username = "dev_app_user"
      password = random_password.environment["dev"].result
      database = "dev_db"
      host     = module.rds.db_address
      port     = 3306
    })

    qa = jsonencode({
      username = "qa_app_user"
      password = random_password.environment["qa"].result
      database = "qa_db"
      host     = module.rds.db_address
      port     = 3306
    })

    prod = jsonencode({
      username = "prod_app_user"
      password = random_password.environment["prod"].result
      database = "prod_db"
      host     = module.rds.db_address
      port     = 3306
    })
  }
}

module "monitoring" {
  source = "../../modules/monitoring"

  project_name            = var.project_name
  rds_instance_identifier = module.rds.db_instance_id
  alert_email             = var.alert_email
}

data "aws_caller_identity" "current" {}

data "aws_partition" "current" {}

module "iam" {
  source = "../../modules/iam"

  project_name              = var.project_name
  aws_region                = var.aws_region
  oidc_provider_arn         = module.eks.oidc_provider_arn
  oidc_issuer_url           = trimprefix(module.eks.cluster_oidc_issuer_url, "https://")
  secrets_kms_key_arn       = module.secrets.kms_key_arn
  application_log_group_arn = module.monitoring.application_log_group_arn

  secret_arn_prefix = "arn:${data.aws_partition.current.partition}:secretsmanager:${var.aws_region}:${data.aws_caller_identity.current.account_id}:secret:${var.project_name}/*"
}
