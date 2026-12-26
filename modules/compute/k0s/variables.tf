variable "name_prefix" {
  type        = string
  description = "Optional resource name prefix (e.g. k0s-dev, k0s-stag, k0s-prod)"
  default     = ""
}

variable "ami" {}
variable "instance_type" {
  type    = string
  default = null
}
variable "master_instance_type" {
  type        = string
  description = "Instance type for the k0s master node (falls back to instance_type if null)"
  default     = null
}
variable "worker_instance_type" {
  type        = string
  description = "Instance type for k0s worker nodes (falls back to instance_type if null)"
  default     = null
}
variable "master_root_volume_size" {
  type        = number
  description = "Root EBS volume size (GiB) for the k0s master node"
  default     = 8
}
variable "worker_root_volume_size" {
  type        = number
  description = "Root EBS volume size (GiB) for k0s worker nodes"
  default     = 30
}

variable "key_name" {
  description = "SSH key name (provided by keypair module)"
}

variable "subnet_ids" {}
variable "k0s_sg_id" {}

variable "nodes" {
  description = "Static placement plan for all k0s nodes"
  type = map(object({
    subnet_index     = number
    private_ip       = string
    instance_type    = optional(string)
    root_volume_size = optional(number)
  }))
}
