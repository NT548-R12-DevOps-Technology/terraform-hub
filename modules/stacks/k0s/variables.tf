variable "platform" {
  type    = string
  default = "k0s"
}

variable "env_short" {
  type = string
}

variable "vpc_cidr" {
  type = string
}

variable "vpn_cidr" {
  type    = string
  default = "10.8.0.0/24"
}

variable "my_ip_cidr" {
  type    = string
  default = null
}

variable "azs" {
  type    = list(string)
  default = []
}

variable "az_count" {
  type    = number
  default = 3
}

variable "subnet_newbits" {
  type    = number
  default = 8
}

variable "public_subnet_indexes" {
  type    = list(number)
  default = [1, 2, 3]
}

variable "k8s_subnet_indexes" {
  type    = list(number)
  default = [11, 12, 13]
}

variable "observ_subnet_indexes" {
  type    = list(number)
  default = [21, 22, 23]
}

variable "key_name" {
  type    = string
  default = null
}

variable "public_key_path" {
  type = string
}

variable "ami_id" {
  type    = string
  default = null
}

variable "enable_shared_peering" {
  type    = bool
  default = true
}

variable "shared_vpc_id" {
  type    = string
  default = null
}

variable "shared_vpc_cidr" {
  type    = string
  default = "10.19.0.0/16"
}

variable "shared_private_route_table_id" {
  type    = string
  default = null
}

variable "shared_public_route_table_id" {
  type    = string
  default = null
}

variable "enable_openvpn" {
  type    = bool
  default = false
}

variable "openvpn_instance_type" {
  type    = string
  default = "t3.micro"
}

variable "openvpn_public_subnet_index" {
  type    = number
  default = 2
}

variable "k0s_master_instance_type" {
  type    = string
  default = "t3.small"
}

variable "k0s_worker_instance_type" {
  type    = string
  default = "t3.medium"
}

variable "k0s_master_root_volume_size" {
  type    = number
  default = 8
}

variable "k0s_worker_root_volume_size" {
  type    = number
  default = 30
}

variable "k0s_nodes" {
  type = map(object({
    subnet_index     = number
    private_ip       = string
    instance_type    = optional(string)
    root_volume_size = optional(number)
  }))
}

variable "enable_kubernetes_alb" {
  type    = bool
  default = true
}

variable "alb_target_port" {
  type    = number
  default = 30293
}
