# Environment Configuration Examples

The files in this directory contain workload environment examples:

- dev/terraform.tfvars
- qa/terraform.tfvars
- prod/terraform.tfvars

They describe environment-specific settings such as replica counts,
namespace names, database names and log levels.

IMPORTANT:

The shared infrastructure root is terraform/platform/shared.

These environment files are not automatically loaded by that root.
Do not pass them to the shared infrastructure root because its variables
do not represent the complete application workload configuration.

Use these values when configuring the application overlays in Repo 3.
Keep infrastructure provisioning and application environment configuration
separate.

Repo 2 provisions the shared AWS infrastructure.
Repo 3 manages Kubernetes application environment deployment.