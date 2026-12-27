# Enterprise AWS Infrastructure

2027 Project - Repo 2

This repository defines the shared AWS infrastructure and Kubernetes
platform foundation for an enterprise three-tier application.

## Architecture

- AWS Region: ap-southeast-2
- CloudFront and global WAF: us-east-1
- VPC: 10.0.0.0/16
- Two Availability Zones
- Public, private application and private database subnets
- Amazon EKS
- Amazon ECR
- Amazon RDS for MySQL
- AWS Secrets Manager and KMS
- Application Load Balancer
- CloudFront and AWS WAF
- CloudWatch, CloudTrail and SNS
- Prometheus, Grafana and Alertmanager
- Fluent Bit and OpenTelemetry
- Argo CD and Argo Rollouts
- EBS CSI and encrypted gp3 storage

## Repository responsibilities

Repo 1:
Application source code and application container images.

Repo 2:
AWS infrastructure, security, networking, database foundation,
monitoring, logging and Kubernetes platform components.

Repo 3:
Kubernetes application manifests, environment overlays and GitOps
deployment configuration.

## Terraform layout

terraform/bootstrap:
Creates the remote Terraform state bucket.

terraform/platform/shared:
Shared VPC, EKS, ECR, RDS, Secrets Manager, IAM and monitoring.

terraform/global/cloudfront-waf:
Global CloudFront distribution and WAF configuration.

terraform/modules:
Reusable infrastructure modules.

terraform/environments:
Workload configuration examples. These are not automatically loaded
by the shared infrastructure root.

## Important configuration

Before any deployment:

1. Replace the remote state bucket placeholder in backend.hcl.
2. Confirm AWS account and region.
3. Review the EKS Kubernetes version and node sizing.
4. Configure the private EKS API access path.
5. Review IAM roles and OIDC trust relationships.
6. Confirm database credentials and Secrets Manager permissions.
7. Replace ALB certificate, security group and DNS placeholders.
8. Confirm CloudFront origin certificate and DNS.
9. Configure Grafana credentials securely.
10. Confirm application health endpoints and Prometheus metrics.
11. Replace ECR image placeholders with immutable image tags.

## Deployment safety

No AWS resources are created simply by cloning this repository.

Terraform bootstrap, Terraform plans and Terraform applies are separate
operations. Review costs and resource changes before provisioning.

Do not commit passwords, access keys, populated secrets or production
credentials.