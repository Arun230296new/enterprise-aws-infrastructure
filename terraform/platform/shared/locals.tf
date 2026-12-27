locals {
  project_name = "enterprise-three-tier"

  common_tags = {
    Project    = local.project_name
    ManagedBy  = "Terraform"
    Repository = "enterprise-aws-infrastructure"
  }

  eks_cluster_name = "${local.project_name}-eks"

  kubernetes_namespaces = [
    "dev",
    "qa",
    "prod"
  ]
}
