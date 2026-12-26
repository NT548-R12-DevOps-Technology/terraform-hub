data "http" "my_ip" {
  count = var.enable_openvpn && var.my_ip_cidr == null ? 1 : 0
  url   = "https://checkip.amazonaws.com"
}

data "aws_availability_zones" "available" {
  count = length(var.azs) == 0 ? 1 : 0
  state = "available"
}

data "aws_ami" "ubuntu_2204" {
  count       = var.ami_id == null ? 1 : 0
  most_recent = true
  owners      = ["099720109477"]

  filter {
    name   = "name"
    values = ["ubuntu/images/hvm-ssd/ubuntu-jammy-22.04-amd64-server-*"]
  }
}

data "aws_vpc" "shared" {
  count = var.enable_shared_peering && var.shared_vpc_id == null ? 1 : 0

  filter {
    name   = "tag:Name"
    values = ["${var.platform}-shared-vpc"]
  }
}

data "aws_route_table" "shared_private" {
  count  = var.enable_shared_peering && var.shared_private_route_table_id == null ? 1 : 0
  vpc_id = local.shared_vpc_id

  filter {
    name   = "tag:Name"
    values = ["${var.platform}-shared-private-rt"]
  }
}

data "aws_route_table" "shared_public" {
  count  = var.enable_shared_peering && var.shared_public_route_table_id == null ? 1 : 0
  vpc_id = local.shared_vpc_id

  filter {
    name   = "tag:Name"
    values = ["${var.platform}-shared-public-rt"]
  }
}

locals {
  name_prefix = "${var.platform}-${var.env_short}"
  key_name    = coalesce(var.key_name, "${local.name_prefix}-key")
  my_ip_cidr  = var.enable_openvpn ? (var.my_ip_cidr != null ? var.my_ip_cidr : "${trimspace(data.http.my_ip[0].response_body)}/32") : "0.0.0.0/32"
  azs         = length(var.azs) > 0 ? var.azs : slice(data.aws_availability_zones.available[0].names, 0, var.az_count)
  ami_id      = var.ami_id != null ? var.ami_id : data.aws_ami.ubuntu_2204[0].id

  public_subnets        = [for i in var.public_subnet_indexes : cidrsubnet(var.vpc_cidr, var.subnet_newbits, i)]
  k8s_private_subnets   = [for i in var.k8s_subnet_indexes : cidrsubnet(var.vpc_cidr, var.subnet_newbits, i)]
  observability_subnets = [for i in var.observ_subnet_indexes : cidrsubnet(var.vpc_cidr, var.subnet_newbits, i)]

  shared_vpc_id                 = var.enable_shared_peering ? (var.shared_vpc_id != null ? var.shared_vpc_id : data.aws_vpc.shared[0].id) : null
  shared_vpc_cidr               = var.enable_shared_peering ? (var.shared_vpc_cidr != null ? var.shared_vpc_cidr : data.aws_vpc.shared[0].cidr_block) : null
  shared_private_route_table_id = var.enable_shared_peering ? (var.shared_private_route_table_id != null ? var.shared_private_route_table_id : data.aws_route_table.shared_private[0].id) : null
  shared_public_route_table_id  = var.enable_shared_peering ? (var.shared_public_route_table_id != null ? var.shared_public_route_table_id : data.aws_route_table.shared_public[0].id) : null
}

module "keypair" {
  source = "../../keypair"

  key_name   = local.key_name
  public_key = file(var.public_key_path)
}

module "network" {
  source = "../../network"

  name_prefix           = local.name_prefix
  vpc_cidr              = var.vpc_cidr
  azs                   = local.azs
  public_subnets        = local.public_subnets
  k8s_private_subnets   = local.k8s_private_subnets
  observability_subnets = local.observability_subnets
}

module "shared_peering" {
  count  = var.enable_shared_peering ? 1 : 0
  source = "../../vpc-peering"

  name_prefix                   = local.name_prefix
  env_vpc_id                    = module.network.vpc_id
  env_vpc_cidr                  = var.vpc_cidr
  env_private_route_table_id    = module.network.private_route_table_id
  shared_vpc_id                 = local.shared_vpc_id
  shared_vpc_cidr               = local.shared_vpc_cidr
  shared_private_route_table_id = local.shared_private_route_table_id
  shared_public_route_table_id  = local.shared_public_route_table_id
}

module "security" {
  source = "../../security"

  name_prefix     = local.name_prefix
  vpc_id          = module.network.vpc_id
  vpc_cidr        = var.vpc_cidr
  shared_vpc_cidr = var.enable_shared_peering ? local.shared_vpc_cidr : null
  my_ip_cidr      = local.my_ip_cidr
  vpn_cidr        = var.vpn_cidr
}

module "k0s" {
  source = "../../compute/k0s"

  name_prefix             = local.name_prefix
  ami                     = local.ami_id
  master_instance_type    = var.k0s_master_instance_type
  worker_instance_type    = var.k0s_worker_instance_type
  master_root_volume_size = var.k0s_master_root_volume_size
  worker_root_volume_size = var.k0s_worker_root_volume_size
  key_name                = module.keypair.key_name
  subnet_ids              = module.network.k8s_private_subnet_ids
  k0s_sg_id               = module.security.k0s_sg_id
  nodes                   = var.k0s_nodes
}

module "openvpn" {
  count  = var.enable_openvpn ? 1 : 0
  source = "../../compute/openvpn"

  name_prefix      = local.name_prefix
  ami              = local.ami_id
  instance_type    = var.openvpn_instance_type
  key_name         = module.keypair.key_name
  public_subnet_id = module.network.public_subnet_ids[var.openvpn_public_subnet_index]
  openvpn_sg_id    = module.security.openvpn_sg_id
}

module "openvpn_routing" {
  count  = var.enable_openvpn ? 1 : 0
  source = "../../routing/openvpn"

  private_route_table_id = module.network.private_route_table_id
  vpn_cidr               = var.vpn_cidr
  openvpn_eni_id         = module.openvpn[0].eni_id
}

module "kubernetes_alb" {
  count  = var.enable_kubernetes_alb ? 1 : 0
  source = "../../alb/kubernetes"

  name                 = "${local.name_prefix}-alb"
  vpc_id               = module.network.vpc_id
  subnet_ids           = module.network.public_subnet_ids
  alb_sg_id            = module.security.alb_sg_id
  target_port          = var.alb_target_port
  health_check_matcher = "200-404"
  instance_ids         = module.k0s.worker_instance_ids
}
