# Deployment Order

## Phase 1 - Bootstrap
1. Review Terraform bootstrap configuration.
2. Prepare remote state storage and locking.
3. Confirm encryption and access restrictions.

## Phase 2 - AWS Infrastructure
1. Networking and VPC.
2. Security groups.
3. EKS and managed node group.
4. IAM and OIDC.
5. ECR repositories.
6. RDS MySQL.
7. Secrets Manager.
8. CloudWatch and SNS.

## Phase 3 - Global Infrastructure
1. Review CloudFront and WAF configuration.
2. Confirm ALB origin and certificates.
3. Deploy CloudFront and WAF.
4. Configure DNS.

## Phase 4 - Kubernetes Platform
1. AWS Load Balancer Controller.
2. Argo CD.
3. External Secrets.
4. Argo Rollouts.
5. Fluent Bit.
6. Prometheus and Grafana.
7. OpenTelemetry.
8. Ingress and network policies.

## Phase 5 - Application
1. Connect Repo 3 to Argo CD.
2. Deploy DEV and validate.
3. Deploy QA and validate.
4. Deploy PROD using Canary.
5. Verify monitoring, logging and rollback.

Do not deploy until configuration review and explicit approval are complete.
