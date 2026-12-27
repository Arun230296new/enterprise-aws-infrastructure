# Enterprise Kubernetes Platform Components

AWS Region: ap-southeast-2

This repository contains infrastructure and platform configuration.
Application environment overlays are maintained in Repo 3.

## Ingress and traffic

AWS Load Balancer Controller provisions the Application Load Balancer.

Production examples are in:
- ingress/examples/prod-frontend-ingress.yaml
- ingress/examples/prod-backend-ingress.yaml

Both use the enterprise-prod ALB group.

Replace the Terraform ALB security group ID, ACM certificate ARN and
production hostname before deployment.

The ALB target type is IP. The EKS cluster must have working VPC CNI
networking and the controller must have its IRSA role.

CloudFront connects to the ALB over HTTPS. Confirm the origin certificate
and DNS configuration before enabling the distribution.

## Storage

The gp3 StorageClass uses:
- EBS CSI provisioner
- Encrypted gp3 volumes
- WaitForFirstConsumer binding
- Volume expansion
- Delete reclaim policy

The EBS CSI add-on and its IAM permissions must be installed before
creating persistent volume claims.

The Delete reclaim policy means a dynamically provisioned EBS volume
can be deleted when its PVC and PV are released. Use a Retain policy
for data that must survive workload removal.

## Logging

Fluent Bit runs as a DaemonSet using the AWS for Fluent Bit image.

It collects container logs and sends them to:
- /enterprise-three-tier/application

The CloudWatch log group is managed by Terraform. Automatic log group
creation is disabled.

The Fluent Bit service account uses IRSA. Replace the role ARN
placeholder with the Terraform output.

The IAM role must allow the CloudWatch Logs actions required by the
output plugin on the application log group and its streams.

## Monitoring

The kube-prometheus-stack values configure:
- Prometheus
- Grafana
- Alertmanager
- Node Exporter
- kube-state-metrics

Prometheus retention is seven days. Grafana, Prometheus and Alertmanager
use gp3-backed persistent volumes.

Create the grafana-admin Secret securely before installing the chart.
The example Secret file contains placeholders and must not be applied
without replacing them.

## OpenTelemetry

The OpenTelemetry Collector accepts OTLP:
- gRPC: 4317
- HTTP: 4318

The current exporter is debug. It is suitable for initial integration
and troubleshooting, not long-term production telemetry storage.

Configure a supported production exporter and secure its credentials
before routing production telemetry to an external backend.

## Argo Rollouts

Production frontend and backend examples use Canary with ALB traffic
routing. The backend Blue-Green manifest is an alternative.

DEV and QA use standard Kubernetes RollingUpdate deployments.

Review the Argo Rollouts README and examples before integrating them
with Repo 3.

## Deployment safety

These manifests do not create AWS resources by themselves.

Review chart versions, image tags, IAM role ARNs, hostnames, certificates,
storage requirements and application metrics before deployment.