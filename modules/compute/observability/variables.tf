variable "name_prefix" {
  type        = string
  description = "Optional resource name prefix (e.g. k0s-shared)"
  default     = ""
}

variable "ami" {}
variable "instance_type" {}

variable "root_volume_size" {
  type        = number
  description = "Default root EBS volume size (GiB)"
  default     = 20
}

variable "key_name" {
  description = "SSH key name (from keypair module)"
}

variable "subnet_ids" {}
variable "observability_sg_id" {}

variable "nodes" {
  description = "Static placement plan for observability and storage instances"
  type = map(object({
    subnet_index     = number
    private_ip       = string
    instance_type    = optional(string)
    root_volume_size = optional(number)
  }))
}
