# Platform Components

Region: ap-southeast-2

## Ingress

AWS Load Balancer Controller provisions the Application Load Balancer.
The production ingress routes:

- /api -> backend-active on port 3000
- / -> frontend-stable on port 80

CloudFront uses the ALB DNS name as its origin and connects over HTTPS.

Before deployment, replace:
- VPC ID in aws-load-balancer-controller/values.yaml
- AWS account ID in IAM role ARNs
- ACM certificate ARN in examples/prod-ingress.yaml
- app.example.com with the production application hostname

The AWS Load Balancer Controller IAM role must have the official AWS Load Balancer Controller policy and an EKS OIDC trust relationship.

## Logging

Fluent Bit collects container logs and sends them to:
- /enterprise-eks/application

The Fluent Bit IAM role requires only the CloudWatch Logs permissions needed to create log groups/streams and publish log events.

## Monitoring

kube-prometheus-stack provides:
- Prometheus
- Grafana
- Alertmanager
- Node Exporter
- kube-state-metrics

Grafana uses an existing Kubernetes Secret named grafana-admin.
The Secret must contain admin-user and admin-password keys.

Persistent volumes use the gp3 StorageClass.

## OpenTelemetry

The OpenTelemetry Collector accepts OTLP over:
- gRPC: 4317
- HTTP: 4318

The current exporter is debug for initial integration. Configure a production telemetry backend before enabling long-term telemetry collection.

## Argo Rollouts

Production frontend and backend examples use Canary with ALB traffic routing.
The backend Blue-Green manifest is an alternative example, not an additional workload to deploy alongside the main backend Rollout.

DEV and QA continue to use standard Kubernetes RollingUpdate deployments.
