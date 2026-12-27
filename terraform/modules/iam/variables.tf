variable "project_name" {
  description = "Project identifier"
  type        = string
}

variable "oidc_provider_arn" {
  description = "EKS OIDC provider ARN"
  type        = string
}

variable "oidc_issuer_url" {
  description = "EKS OIDC issuer URL without https://"
  type        = string
}

variable "namespace" {
  description = "Kubernetes namespace for External Secrets"
  type        = string
  default     = "external-secrets"
}

variable "service_account_name" {
  description = "Kubernetes service account name"
  type        = string
  default     = "external-secrets"
}

variable "secret_arn_prefix" {
  description = "Secrets Manager ARN prefix allowed to this role"
  type        = string
}
