# Configuration Checklist

## AWS
- [ ] Confirm account, region and service quotas.
- [ ] Review VPC and subnet CIDRs.
- [ ] Review NAT Gateway costs.
- [ ] Confirm Terraform remote state and locking.
- [ ] Configure budgets and billing alerts.

## IAM and EKS
- [ ] Verify OIDC provider.
- [ ] Verify External Secrets IAM role.
- [ ] Verify AWS Load Balancer Controller IAM role.
- [ ] Verify Fluent Bit IAM role.
- [ ] Verify KMS decrypt permissions.
- [ ] Verify namespaces and service accounts.

## Database
- [ ] Verify private RDS configuration.
- [ ] Verify database credentials.
- [ ] Verify Secrets Manager integration.
- [ ] Review database bootstrap SQL.

## Edge and ingress
- [ ] Verify regional ALB certificate.
- [ ] Verify CloudFront certificate in us-east-1.
- [ ] Verify DNS and HTTPS.
- [ ] Verify WAF rules.
- [ ] Verify CloudFront API forwarding.

## Monitoring
- [ ] Verify CloudWatch log groups.
- [ ] Verify SNS subscription.
- [ ] Verify Prometheus storage.
- [ ] Configure Grafana admin Secret.
- [ ] Verify Fluent Bit permissions.
- [ ] Connect OpenTelemetry to a persistent backend.

## Cross-repository
- [ ] Verify ECR image names.
- [ ] Verify container ports and health endpoints.
- [ ] Verify Repo 3 GitOps paths.
- [ ] Verify service names and namespaces.
- [ ] Verify Canary analysis metrics.
