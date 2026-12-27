# Deployment Order

Do not execute deployment steps until the configuration and cost review
has been completed.

## Phase 1 - State bootstrap

1. Review terraform/bootstrap.
2. Choose a globally unique S3 state bucket name.
3. Enable state encryption and versioning.
4. Create the state bucket.
5. Update backend.hcl files with the actual bucket name.
6. Migrate state only after confirming the backend configuration.

Bootstrap state remains separate from platform state.

## Phase 2 - Shared AWS infrastructure

1. VPC and subnet networking.
2. Internet and NAT routing.
3. Security groups.
4. EKS cluster and managed node group.
5. EKS OIDC provider.
6. EBS CSI add-on and gp3 StorageClass.
7. ECR repositories.
8. RDS MySQL and private database subnet group.
9. KMS and Secrets Manager.
10. IAM roles and policies.
11. CloudWatch log groups, alarms and SNS.
12. CloudTrail audit trail.

The EKS API endpoint is private. Administrative access and CI/CD
runners must have a valid network path into the VPC.

## Phase 3 - Global delivery

1. Confirm the ALB origin hostname and HTTPS certificate.
2. Configure CloudFront and WAF in us-east-1.
3. Configure the viewer certificate and DNS aliases.
4. Confirm API requests are not cached.
5. Verify the origin request policy and host routing.

## Phase 4 - Kubernetes platform

1. AWS Load Balancer Controller.
2. Argo CD.
3. External Secrets Operator.
4. Argo Rollouts.
5. Fluent Bit.
6. Prometheus and Grafana.
7. OpenTelemetry Collector.
8. Network policies and ingress resources.
9. Persistent storage.

## Phase 5 - Application delivery

1. Build and publish application images through Repo 1 pipeline.
2. Use immutable image tags.
3. Configure Repo 3 GitOps overlays.
4. Deploy DEV and verify health.
5. Deploy QA and perform validation.
6. Deploy PROD using controlled Canary.
7. Verify monitoring, logs, alerts and rollback behavior.

## Before production

- Verify database backups and restore procedure.
- Verify secret access from each environment.
- Verify application health and metrics.
- Verify Canary analysis metrics exist.
- Verify ALB listener rules and health checks.
- Verify CloudFront API caching is disabled.
- Verify rollback procedures.
- Review AWS costs and alert thresholds.
## Mandatory EKS access prerequisite

Before installing Kubernetes components, configure the private administrative
access path documented in `docs/eks-private-access.md`.

The Jenkins EC2 runner must be able to reach the private EKS API endpoint.
The Jenkins host and its IAM/SSM configuration are not created by this
repository.
