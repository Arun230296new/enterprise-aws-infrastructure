# Architecture

## AWS Infrastructure
- Region: ap-southeast-2
- CloudFront and WAF: us-east-1
- VPC: 10.0.0.0/16
- Two Availability Zones
- Public, private application and private database subnets
- EKS shared cluster with dev, qa and prod namespaces
- Private RDS MySQL

## Application Traffic
CloudFront -> AWS WAF -> Application Load Balancer -> Kubernetes Services -> Frontend and Backend -> RDS MySQL.

## GitOps
Argo CD manages deployments from Repo 3. Argo Rollouts provides production Canary deployment and a Blue-Green alternative.

## Observability
CloudWatch, Fluent Bit, Prometheus, Grafana, Alertmanager and OpenTelemetry.
