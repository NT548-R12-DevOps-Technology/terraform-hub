variable "name_prefix" {
  description = "Resource name prefix (e.g. k0s-dev, k0s-stag, k0s-prod, k0s-shared)"
  type        = string
  default     = "k0s-staging"
}

variable "vpc_id" {}
variable "vpc_cidr" {}
variable "my_ip_cidr" {}

variable "shared_vpc_cidr" {
  description = "Optional peered shared observability VPC CIDR allowed to scrape k0s nodes"
  type        = string
  default     = null
}

variable "allowed_workload_cidrs" {
  description = "Optional peered workload VPC CIDRs allowed to push metrics/logs to observability"
  type        = list(string)
  default     = []
}

variable "eks_cluster_security_group_id" {
  description = "EKS cluster control plane security group ID"
  type        = string
  default     = null
}

variable "enable_eks_support" {
  description = "Enable EKS-related security groups and private endpoint access rules"
  type        = bool
  default     = false
}

variable "vpn_cidr" {
  description = "OpenVPN subnet CIDR"
  type        = string
  default     = null
}
