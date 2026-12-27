# Argo Rollouts

Argo Rollouts provides progressive delivery for the PROD environment.

## Installation

Install the official Argo Rollouts Helm chart into the argo-rollouts namespace.
The controller manages Rollout resources in application namespaces.

## Deployment strategies

DEV:
- Kubernetes Deployment
- RollingUpdate strategy
- Readiness and liveness probes

QA:
- Kubernetes Deployment
- RollingUpdate strategy
- Validation before promotion to PROD

PROD:
- Frontend: Canary
- Backend: Blue-Green example
- Blue-Green can also be used as an alternative frontend strategy.

## Canary

The frontend example:
1. Sends 20% traffic to the canary.
2. Pauses for observation.
3. Runs the application error-rate AnalysisTemplate.
4. Increases traffic to 50%.
5. Runs analysis again.
6. Promotes to 100% when successful.

An unsuccessful analysis aborts the rollout. The stable ReplicaSet remains
available for rollback.

The example uses the NGINX traffic-routing integration. The corresponding
Ingress must use the NGINX Ingress Controller and the stable ingress name.

## Blue-Green

The backend example maintains:
- backend-active
- backend-preview

Automatic promotion is disabled. The new version must be checked before
promotion. The active service switches to the new ReplicaSet after approval.

## Required integration

- Prometheus must expose the queried HTTP request metrics.
- The NGINX ingress controller must support Argo Rollouts traffic routing.
- Application Services and Ingress resources must use matching names.
- Replace example image placeholders with immutable ECR image tags.
- Keep production secrets outside these manifests.

These examples are reference manifests. Integrate them with Repo 3's
Kustomize overlays before applying them to a cluster.
