variable "region" {
  type = string
}

variable "vpc_cidr" {
  type = string
}

variable "allowed_workload_cidrs" {
  type    = list(string)
  default = []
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

variable "openvpn_instance_type" {
  type    = string
  default = "t3.micro"
}

variable "openvpn_public_subnet_index" {
  type    = number
  default = 2
}

variable "observability_instance_type" {
  type    = string
  default = "t3.small"
}

variable "observability_root_volume_size" {
  type    = number
  default = 20
}

variable "observability_nodes" {
  type = map(object({
    subnet_index     = number
    private_ip       = string
    instance_type    = optional(string)
    root_volume_size = optional(number)
  }))
}

variable "enable_harbor_minio" {
  type    = bool
  default = false
}

variable "harbor_minio_instance_type" {
  type    = string
  default = "t3.medium"
}

variable "harbor_minio_root_volume_size" {
  type    = number
  default = 50
}

variable "harbor_minio_nodes" {
  type = map(object({
    subnet_index     = number
    private_ip       = string
    instance_type    = optional(string)
    root_volume_size = optional(number)
  }))
  default = {}
}

variable "ansible_inventory_dir" {
  type = string
}
