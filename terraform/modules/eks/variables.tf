variable "project_name" {
  description = "Project identifier"
  type        = string
}

variable "cluster_version" {
  description = "Kubernetes version supported by Amazon EKS"
  type        = string
  default     = "1.34"
}

variable "private_subnet_ids" {
  description = "Private subnets for EKS control plane and worker nodes"
  type        = list(string)
}

variable "node_instance_types" {
  type    = list(string)
  default = ["t3.medium"]
}

variable "node_desired_size" {
  type    = number
  default = 2
}

variable "node_min_size" {
  type    = number
  default = 2
}

variable "node_max_size" {
  type    = number
  default = 4
}

variable "node_security_group_id" {
  description = "Additional security group for EKS worker nodes"
  type        = string
}
variable "cluster_public_access_cidrs" {
  description = "Allowed public EKS API CIDRs. Restrict to the Jenkins host."
  type        = list(string)
  default     = ["3.24.110.88/32"]
}