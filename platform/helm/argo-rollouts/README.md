# Argo Rollouts and Deployment Strategies

## Environment strategy

| Environment | Workload | Strategy |
|---|---|---|
| DEV | Frontend and backend | Kubernetes RollingUpdate |
| QA | Frontend and backend | Kubernetes RollingUpdate |
| PROD | Frontend and backend | Argo Rollouts Canary |
| PROD alternative | Backend example | Argo Rollouts Blue-Green |

## DEV and QA

The dev-qa-deployments.yaml file demonstrates standard Kubernetes Deployments.

- RollingUpdate
- maxSurge: 1
- maxUnavailable: 0
- Readiness and liveness probes
- Revision history retained for rollback

The actual environment overlays are managed in Repo 3.

## PROD Canary

The frontend and backend use independent Rollout resources and independent
ALB ingress resources.

Frontend:
- Stable service: frontend-stable
- Canary service: frontend-canary
- Ingress: enterprise-prod-frontend-ingress

Backend:
- Stable service: backend-active
- Canary service: backend-preview
- Ingress: enterprise-prod-backend-ingress

Traffic progression:
1. 20% canary traffic.
2. Observe for two minutes.
3. Run Prometheus error-rate analysis.
4. Increase to 50%.
5. Observe for five minutes.
6. Run analysis again.
7. Increase to 100% if analysis succeeds.

An unsuccessful analysis aborts the rollout. The stable ReplicaSet remains
available for rollback.

The two ingress resources share the enterprise-prod ALB group. Confirm
listener rule priorities and the AWS Load Balancer Controller's behavior
before deployment.

## Blue-Green alternative

backend-bluegreen.yaml is a separate example. It uses dedicated
backend-bluegreen-active and backend-bluegreen-preview Services.

Automatic promotion is disabled. An operator reviews the preview version
before promoting it.

Do not apply the Blue-Green alternative alongside the Canary backend
as the active production backend without planning the service and ingress
cutover.

## Metrics requirement

The AnalysisTemplate expects Prometheus to scrape:

http_requests_total

It expects labels:
- namespace
- status

The application must expose this metric and Prometheus must scrape it.
The metric name and labels must be verified against the actual application
instrumentation before production use. If these metrics are absent, analysis
will not provide a valid promotion decision.

## Health checks

Frontend:
- Readiness: /
- Liveness: /

Backend:
- Readiness: /health
- Liveness: /health

These endpoints must exist and return successful HTTP responses.

## Installation and integration

Install the official Argo Rollouts controller and CRDs in the
argo-rollouts namespace.

The AWS Load Balancer Controller must support Argo Rollouts ALB traffic
routing. Use a supported controller version and verify its documented
requirements.

Replace image tags with immutable ECR image tags.

Production secrets must be provided through External Secrets Operator.
Do not commit credentials to Git.

These files are deployment examples. Repo 3 remains the source of truth
for application environment overlays.