variable "project_name" {
  description = "Project identifier"
  type        = string
}

variable "alb_origin_domain_name" {
  description = "Application load balancer DNS hostname"
  type        = string
}

variable "acm_certificate_arn" {
  description = "ACM certificate ARN created in us-east-1"
  type        = string
}

variable "aliases" {
  description = "Custom CloudFront domain names"
  type        = list(string)
  default     = []
}

variable "api_origin_request_policy_id" {
  description = "CloudFront origin request policy ID for API requests"
  type        = string
}

variable "waf_rate_limit" {
  description = "Maximum requests per IP in the WAF evaluation window"
  type        = number
  default     = 2000
}
