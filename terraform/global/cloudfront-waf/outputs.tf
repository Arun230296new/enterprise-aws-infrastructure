output "cloudfront_distribution_id" {
  value = module.cdn.cloudfront_distribution_id
}

output "cloudfront_domain_name" {
  value = module.cdn.cloudfront_domain_name
}

output "cloudfront_hosted_zone_id" {
  value = module.cdn.cloudfront_hosted_zone_id
}

output "waf_web_acl_arn" {
  value = module.cdn.waf_web_acl_arn
}
