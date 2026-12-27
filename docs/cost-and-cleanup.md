# Cost and Cleanup

## Potential AWS costs
- EKS control plane and EC2 worker nodes.
- NAT Gateway and data processing.
- Application Load Balancer.
- RDS instance and storage.
- EBS persistent volumes.
- CloudWatch logs.
- CloudFront and WAF.
- Public IPv4 addresses.

## Before deployment
1. Estimate costs.
2. Configure AWS Budgets.
3. Review resource sizes.
4. Avoid leaving unused resources running.

## Cleanup
1. Remove application workloads.
2. Remove platform components.
3. Review load balancers and persistent volumes.
4. Back up database data.
5. Review RDS final snapshot and deletion protection.
6. Destroy Terraform-managed resources in dependency order.
7. Verify resources in every region.
8. Retain Terraform state as required.
