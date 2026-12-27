# Argo Rollouts and Deployment Strategies

## Environment strategy

- DEV: Kubernetes RollingUpdate.
- QA: Kubernetes RollingUpdate.
- PROD: Frontend and backend Argo Rollouts Canary.
- PROD alternative: Separate backend Blue-Green example.

## Production Canary

Frontend:
- Rollout: frontend
- Stable Service: frontend-stable
- Canary Service: frontend-canary
- Container port: 8080
- Service port: 80

Backend:
- Rollout: backend
- Stable Service: backend-active
- Canary Service: backend-preview
- Container port and Service port: 5000

Both production applications use controlled traffic progression:
1. Shift 20% to the canary.
2. Pause for two minutes.
3. Run Pod restart analysis.
4. Shift 50% to the canary.
5. Pause for five minutes.
6. Run analysis again.
7. Shift 100% after successful analysis.

The active Repo 3 AnalysisTemplates query kube-state-metrics through
Prometheus and check Pod restart activity.

This is workload-health analysis, not HTTP 5xx error-rate analysis.

## Optional HTTP error-rate example

examples/analysis-template.yaml is a separate example that expects
http_requests_total with namespace and status labels.

Repo 1 does not currently expose that metric. Do not use this optional
example for active production promotion until application instrumentation
and Prometheus scraping are configured.

## Blue-Green alternative

backend-bluegreen.yaml and backend-bluegreen-services.yaml provide
a separate backend Blue-Green example.

Automatic promotion is disabled. Review the preview version before
promoting it.

Do not activate Blue-Green alongside the active Canary backend without
planning the ingress and service cutover.

## Platform requirements

- EKS cluster and managed node group.
- AWS Load Balancer Controller.
- Argo Rollouts controller and CRDs.
- External Secrets Operator.
- Prometheus and kube-state-metrics.
- VPC CNI NetworkPolicy support enabled.
- gp3 StorageClass.
- Immutable ECR image tags.
- Real ALB certificate ARN, security group ID and DNS hostname.

Repo 3 is the source of truth for application environment overlays.
