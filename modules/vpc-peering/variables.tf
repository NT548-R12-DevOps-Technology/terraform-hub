variable "name_prefix" {
  type = string
}

variable "env_vpc_id" {
  type = string
}

variable "env_vpc_cidr" {
  type = string
}

variable "env_private_route_table_id" {
  type = string
}

variable "shared_vpc_id" {
  type = string
}

variable "shared_vpc_cidr" {
  type = string
}

variable "shared_private_route_table_id" {
  type = string
}

variable "shared_public_route_table_id" {
  type    = string
  default = null
}
