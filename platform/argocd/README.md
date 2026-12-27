# Argo CD and Helm Platform

## Argo CD

Argo CD manages the Kubernetes application deployments from Repo 3:

https://github.com/Arun230296new/enterprise-kubernetes-gitops

Application paths:

- applications/frontend/overlays/dev
- applications/frontend/overlays/qa
- applications/frontend/overlays/prod
- applications/backend/overlays/dev
- applications/backend/overlays/qa
- applications/backend/overlays/prod

The ApplicationSet creates six Argo CD Applications.

Each environment deploys into its matching Kubernetes namespace:
- dev
- qa
- prod

Automated sync, pruning and self-healing are enabled.

## External Secrets

External Secrets Operator retrieves application credentials from AWS Secrets Manager.

The service account uses EKS IRSA. Replace the role ARN placeholder with
the Terraform output `external_secrets_role_arn`.

The ClusterSecretStore uses the AWS Secrets Manager service in ap-southeast-2.

## Installation order

1. Create the EKS cluster.
2. Install Argo CD using the official Argo CD Helm chart.
3. Apply the AppProject.
4. Apply the ApplicationSet.
5. Install External Secrets Operator.
6. Configure its IRSA service account and ClusterSecretStore.

No database passwords or AWS credentials belong in Git.
