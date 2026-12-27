# Global CloudFront and WAF

This is a separate Terraform root for global edge resources.

Region:
- us-east-1

Resources:
- CloudFront distribution
- AWS WAFv2 global Web ACL
- AWS managed Common Rule Set
- AWS managed Known Bad Inputs Rule Set
- Per-IP rate-based blocking rule

Origin:
- Application Load Balancer DNS hostname

Traffic:
- HTTP requests redirect to HTTPS at CloudFront.
- API paths use a separate cache behavior.
- API requests are not cached.
- Static GET/HEAD/OPTIONS requests use the managed optimized caching policy.

Before deployment:
1. Deploy the regional infrastructure.
2. Obtain the deployed ALB DNS hostname.
3. If using a custom domain, create and validate its ACM certificate in us-east-1.
4. Configure DNS to point the custom domain to CloudFront.
5. Set the required values in terraform.tfvars.

Do not use the example ALB hostname as a real endpoint.
