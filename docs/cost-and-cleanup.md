# Cost and Cleanup

## Resources that can incur costs

- EKS control plane.
- EC2 worker nodes.
- NAT Gateway and data processing.
- Application Load Balancer.
- RDS instance, storage and backups.
- EBS persistent volumes.
- CloudWatch log ingestion and retention.
- CloudTrail S3 storage.
- CloudFront requests and data transfer.
- AWS WAF requests and rules.
- Public IPv4 addresses.
- KMS keys.

## Before deployment

1. Estimate the monthly cost.
2. Configure AWS Budgets and billing alerts.
3. Review EKS and RDS instance sizes.
4. Review NAT Gateway requirements.
5. Review log retention.
6. Avoid unnecessary always-on environments.

## Cleanup planning

1. Remove application workloads.
2. Remove platform components.
3. Review ingress resources and load balancers.
4. Review persistent volume claims and EBS volumes.
5. Back up required database data.
6. Review RDS deletion protection and final snapshots.
7. Remove CloudFront and WAF resources when no longer needed.
8. Destroy Terraform-managed resources in dependency order.
9. Retain or securely archive Terraform state.
10. Verify resources in every AWS region.

Do not delete a state bucket before confirming all managed resources
and state backups have been handled.