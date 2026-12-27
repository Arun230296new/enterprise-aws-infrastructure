variable "project_name" {
  description = "Project identifier"
  type        = string
}

variable "aws_region" {
  description = "AWS region hosting the EKS cluster and Secrets Manager"
  type        = string
}

variable "oidc_provider_arn" {
  description = "EKS IAM OIDC provider ARN"
  type        = string
}

variable "oidc_issuer_url" {
  description = "EKS OIDC issuer URL without https://"
  type        = string
}

variable "secret_arn_prefix" {
  description = "Secrets Manager ARN pattern for this project"
  type        = string
}

variable "secrets_kms_key_arn" {
  description = "KMS key ARN used to encrypt project database secrets"
  type        = string
}

variable "application_log_group_arn" {
  description = "CloudWatch application log group ARN"
  type        = string
}

variable "external_secrets_namespace" {
  type    = string
  default = "external-secrets"
}

variable "external_secrets_service_account" {
  type    = string
  default = "external-secrets"
}

variable "load_balancer_namespace" {
  type    = string
  default = "kube-system"
}

variable "load_balancer_service_account" {
  type    = string
  default = "aws-load-balancer-controller"
}

variable "fluent_bit_namespace" {
  type    = string
  default = "logging"
}

variable "fluent_bit_service_account" {
  type    = string
  default = "fluent-bit"
}