# Private EKS Administrative Access

## Cluster endpoint

The EKS Kubernetes API endpoint is private-only.
It is not reachable directly from an ordinary public internet connection.

## Required access path

The administrator and CI/CD runner must execute kubectl from a network
that can reach the EKS private endpoint.

For this project, use the manually managed Jenkins EC2 instance as the
administrative runner.

Recommended arrangement:

- Place Jenkins in a private subnet in the EKS VPC.
- Give the Jenkins EC2 instance an instance profile.
- Enable AWS Systems Manager access using AmazonSSMManagedInstanceCore.
- Allow outbound HTTPS connectivity to the required AWS services.
- Use the existing private subnet NAT route or suitable VPC endpoints.
- Configure the Jenkins security group and node/control-plane security
  group rules to permit the required EKS control-plane communication.
- Configure AWS CLI credentials using the EC2 instance role.
- Configure kubeconfig for the private EKS cluster.

Do not expose the EKS API publicly merely to make Jenkins connectivity work.

## Important

This repository does not create the Jenkins EC2 instance, its instance
profile, or its Systems Manager configuration.

Those resources must be provisioned and reviewed separately before
running kubectl or deploying Kubernetes workloads.

No AWS resources are created by this document.
