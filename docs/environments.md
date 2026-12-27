# Environment Configuration

| Environment | Namespace | Deployment Strategy |
|---|---|---|
| DEV | dev | RollingUpdate |
| QA | qa | RollingUpdate |
| PROD | prod | Argo Rollouts Canary |

All environments share the EKS cluster.
Application settings and database credentials must remain environment-specific.
Never commit passwords, access keys or tokens.
