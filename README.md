# Enterprise AWS Infrastructure

2027 Project - Repo 2

## Architecture
- AWS Region: ap-southeast-2
- CloudFront and WAF: us-east-1
- VPC: 10.0.0.0/16
- Two Availability Zones
- EKS with DEV, QA and PROD namespaces
- ECR, RDS MySQL, Secrets Manager
- ALB, CloudFront and WAF
- CloudWatch, Prometheus, Grafana
- Fluent Bit, OpenTelemetry
- Argo CD and Argo Rollouts

## Related repositories
- Repo 1: Application
- Repo 2: enterprise-aws-infrastructure
- Repo 3: enterprise-kubernetes-gitops

## Deployment
Review all configurations before deployment. No AWS resources are created until Terraform is explicitly executed.
