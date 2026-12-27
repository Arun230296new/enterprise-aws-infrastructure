module "cdn" {
  source = "../../modules/cdn"

  providers = {
    aws           = aws
    aws.us_east_1 = aws.us_east_1
  }

  project_name                  = var.project_name
  alb_origin_domain_name        = var.alb_origin_domain_name
  acm_certificate_arn           = var.acm_certificate_arn
  aliases                       = var.aliases
  api_origin_request_policy_id  = var.api_origin_request_policy_id
  waf_rate_limit                = var.waf_rate_limit
}
