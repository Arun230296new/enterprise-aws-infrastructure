variable "project_name" {
  description = "Project identifier"
  type        = string
  default     = "enterprise-three-tier"
}

variable "alb_origin_domain_name" {
  description = "ALB DNS hostname used as CloudFront origin"
  type        = string
}

variable "acm_certificate_arn" {
  description = "ACM certificate ARN in us-east-1; null uses the CloudFront default certificate"
  type        = string
  default     = null
}

variable "aliases" {
  description = "Custom domain names configured on CloudFront"
  type        = list(string)
  default     = []
}

variable "api_origin_request_policy_id" {
  description = "Managed CloudFront origin request policy ID"
  type        = string
  default     = "b689b0a8-53d0-40ab-baf2-68738e2966ac"
}

variable "waf_rate_limit" {
  description = "Maximum requests per IP in the WAF evaluation window"
  type        = number
  default     = 2000
}
