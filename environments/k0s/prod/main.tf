module "stack" {
  source = "../../../modules/stacks/k0s"

  platform  = "k0s"
  env_short = "prod"

  vpc_cidr   = var.vpc_cidr
  vpn_cidr   = var.vpn_cidr
  my_ip_cidr = var.my_ip_cidr

  azs                   = var.azs
  az_count              = var.az_count
  subnet_newbits        = var.subnet_newbits
  public_subnet_indexes = var.public_subnet_indexes
  k8s_subnet_indexes    = var.k8s_subnet_indexes
  observ_subnet_indexes = var.observ_subnet_indexes

  key_name        = var.key_name
  public_key_path = var.public_key_path
  ami_id          = var.ami_id

  enable_shared_peering         = var.enable_shared_peering
  shared_vpc_id                 = var.shared_vpc_id
  shared_vpc_cidr               = var.shared_vpc_cidr
  shared_private_route_table_id = var.shared_private_route_table_id
  shared_public_route_table_id  = var.shared_public_route_table_id

  enable_openvpn              = var.enable_openvpn
  openvpn_instance_type       = var.openvpn_instance_type
  openvpn_public_subnet_index = var.openvpn_public_subnet_index

  k0s_master_instance_type    = var.k0s_master_instance_type
  k0s_worker_instance_type    = var.k0s_worker_instance_type
  k0s_master_root_volume_size = var.k0s_master_root_volume_size
  k0s_worker_root_volume_size = var.k0s_worker_root_volume_size
  k0s_nodes                   = var.k0s_nodes

  enable_kubernetes_alb = var.enable_kubernetes_alb
  alb_target_port       = var.alb_target_port
}
