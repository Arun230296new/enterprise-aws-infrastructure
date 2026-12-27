# Amazon ECR

Terraform creates two private repositories:

- enterprise-three-tier/frontend
- enterprise-three-tier/backend

## Repository security

- Image tags are immutable.
- Image scanning on push is enabled.
- Repository encryption uses AES-256.
- Lifecycle policy retains the configured number of recent images.

## CI/CD tagging requirement

Use unique image tags for each build.

Recommended format:

<git-commit-sha>

Example:

a1b2c3d4

Do not repeatedly push the same tag because repositories use immutable tags.

The application pipeline must:

1. Build the frontend and backend images.
2. Tag each image with the Git commit SHA.
3. Push each image to its matching ECR repository.
4. Update the deployment repository with the new image tag.

Terraform creates the repositories only when explicitly applied.