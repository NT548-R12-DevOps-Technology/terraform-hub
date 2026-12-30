data "http" "my_ip" {
  count = var.my_ip_cidr == null ? 1 : 0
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

locals {
  name_prefix = "${var.platform}-shared"
  key_name    = coalesce(var.key_name, "${local.name_prefix}-key")
  my_ip_cidr  = var.my_ip_cidr != null ? var.my_ip_cidr : "${trimspace(data.http.my_ip[0].response_body)}/32"
  azs         = length(var.azs) > 0 ? var.azs : slice(data.aws_availability_zones.available[0].names, 0, var.az_count)
  ami_id      = var.ami_id != null ? var.ami_id : data.aws_ami.ubuntu_2204[0].id

  public_subnets        = [for i in var.public_subnet_indexes : cidrsubnet(var.vpc_cidr, var.subnet_newbits, i)]
  k8s_private_subnets   = [for i in var.k8s_subnet_indexes : cidrsubnet(var.vpc_cidr, var.subnet_newbits, i)]
  observability_subnets = [for i in var.observ_subnet_indexes : cidrsubnet(var.vpc_cidr, var.subnet_newbits, i)]
  platform_access_cidrs = distinct(concat([var.vpc_cidr, var.vpn_cidr], var.allowed_workload_cidrs))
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

module "security" {
  source = "../../security"

  name_prefix            = local.name_prefix
  vpc_id                 = module.network.vpc_id
  vpc_cidr               = var.vpc_cidr
  allowed_workload_cidrs = var.allowed_workload_cidrs
  my_ip_cidr             = local.my_ip_cidr
  vpn_cidr               = var.vpn_cidr
}

module "openvpn" {
  source = "../../compute/openvpn"

  name_prefix      = local.name_prefix
  ami              = local.ami_id
  instance_type    = var.openvpn_instance_type
  key_name         = module.keypair.key_name
  public_subnet_id = module.network.public_subnet_ids[var.openvpn_public_subnet_index]
  openvpn_sg_id    = module.security.openvpn_sg_id
}

module "openvpn_routing" {
  source = "../../routing/openvpn"

  private_route_table_id = module.network.private_route_table_id
  vpn_cidr               = var.vpn_cidr
  openvpn_eni_id         = module.openvpn.eni_id
}

module "observability" {
  source = "../../compute/observability"

  name_prefix         = local.name_prefix
  ami                 = local.ami_id
  instance_type       = var.observability_instance_type
  root_volume_size    = var.observability_root_volume_size
  key_name            = module.keypair.key_name
  subnet_ids          = module.network.observability_subnet_ids
  observability_sg_id = module.security.observability_sg_id
  nodes               = var.observability_nodes
}

/* Temporarily disabled: MinIO node commented out.
# -------------------------
# MinIO Node (AZ3)
# -------------------------
resource "aws_security_group" "harbor_minio" {
  count  = var.enable_harbor_minio ? 1 : 0
  name   = "${local.name_prefix}-harbor-minio-sg"
  vpc_id = module.network.vpc_id

  ingress {
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = local.platform_access_cidrs
  }

  ingress {
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = local.platform_access_cidrs
  }

  ingress {
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = local.platform_access_cidrs
  }

  ingress {
    from_port   = 9000
    to_port     = 9001
    protocol    = "tcp"
    cidr_blocks = local.platform_access_cidrs
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

module "harbor_minio" {
  count  = var.enable_harbor_minio ? 1 : 0
  source = "../../compute/observability"

  name_prefix         = local.name_prefix
  ami                 = local.ami_id
  instance_type       = var.harbor_minio_instance_type
  root_volume_size    = var.harbor_minio_root_volume_size
  key_name            = module.keypair.key_name
  subnet_ids          = module.network.observability_subnet_ids
  observability_sg_id = aws_security_group.harbor_minio[0].id
  nodes               = var.harbor_minio_nodes
}
*/
