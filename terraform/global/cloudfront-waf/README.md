# CloudFront and WAF

This root configures the global CloudFront distribution and its CloudFront-scope
AWS WAF Web ACL.

## Regions

- CloudFront viewer ACM certificate: us-east-1
- CloudFront-scope WAF: us-east-1
- Application ALB: ap-southeast-2

## Origin DNS and TLS

Do not use the ALB-generated DNS hostname as the HTTPS origin unless its
certificate name can be validated.

Provide a custom origin DNS name that:

1. Resolves to the application ALB.
2. Is covered by the ALB HTTPS certificate.
3. Is used as alb_origin_domain_name.

The ALB certificate should cover both the origin hostname and the viewer
application hostname when the viewer Host header is forwarded.

The API origin request policy forwards viewer headers, cookies and query
strings. The ingress host rule must match the viewer hostname.

## Cache behavior

- Frontend static GET/HEAD/OPTIONS requests use the managed optimized cache.
- /api/* uses the managed CachingDisabled policy.
- API requests are not shared-cached by CloudFront.
- HTTP viewer requests redirect to HTTPS.

## WAF

The Web ACL includes:

- AWS Managed Common Rule Set
- AWS Managed Known Bad Inputs Rule Set
- Per-IP rate-based blocking
- CloudWatch WAF logging in us-east-1

Review WAF sampled requests and logs before changing managed rule behavior.

## Required values before deployment

- ALB custom origin DNS name
- CloudFront viewer ACM certificate ARN in us-east-1
- Viewer domain aliases
- DNS records for viewer and origin hostnames

No resources are created until Terraform is explicitly initialized and applied.