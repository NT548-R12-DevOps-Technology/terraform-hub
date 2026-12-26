module "stack" {
  source = "../../../modules/stacks/k0s-shared"

  platform = "k0s"

  vpc_cidr               = var.vpc_cidr
  allowed_workload_cidrs = var.allowed_workload_cidrs
  vpn_cidr               = var.vpn_cidr
  my_ip_cidr             = var.my_ip_cidr

  azs                   = var.azs
  az_count              = var.az_count
  subnet_newbits        = var.subnet_newbits
  public_subnet_indexes = var.public_subnet_indexes
  k8s_subnet_indexes    = var.k8s_subnet_indexes
  observ_subnet_indexes = var.observ_subnet_indexes

  key_name        = var.key_name
  public_key_path = var.public_key_path
  ami_id          = var.ami_id

  openvpn_instance_type       = var.openvpn_instance_type
  openvpn_public_subnet_index = var.openvpn_public_subnet_index

  observability_instance_type    = var.observability_instance_type
  observability_root_volume_size = var.observability_root_volume_size
  observability_nodes            = var.observability_nodes

  enable_harbor_minio           = var.enable_harbor_minio
  harbor_minio_instance_type    = var.harbor_minio_instance_type
  harbor_minio_root_volume_size = var.harbor_minio_root_volume_size
  harbor_minio_nodes            = var.harbor_minio_nodes
}
