variable "project_name" {
  description = "Project identifier"
  type        = string
}

variable "alb_origin_domain_name" {
  description = "Custom origin DNS name resolving to the ALB; its name must match the ALB HTTPS certificate"
  type        = string
}

variable "acm_certificate_arn" {
  description = "CloudFront viewer certificate ARN created in us-east-1"
  type        = string
  default     = null
}

variable "aliases" {
  description = "Custom viewer domain names configured on CloudFront"
  type        = list(string)
  default     = []
}

variable "api_origin_request_policy_id" {
  description = "CloudFront managed AllViewer origin request policy ID; forwards viewer Host, cookies and query strings"
  type        = string
  default     = "216adef6-5c7f-47e4-b989-5492eafa07d3"
}

variable "waf_rate_limit" {
  description = "Maximum requests per IP in the WAF evaluation window"
  type        = number
  default     = 2000
}