output "name_prefix" {
  value = local.name_prefix
}

output "vpc_id" {
  value = module.network.vpc_id
}

output "vpc_cidr" {
  value = var.vpc_cidr
}

output "public_route_table_id" {
  value = module.network.public_route_table_id
}

output "private_route_table_id" {
  value = module.network.private_route_table_id
}

output "openvpn_public_ip" {
  value = module.openvpn.public_ip
}

output "observability_nodes" {
  value = module.observability.nodes
}

output "observability_private_ips" {
  value = [for i in module.observability.instances : i.private_ip]
}

/* Temporarily disabled: Harbor + MinIO commented out.
output "harbor_minio_nodes" {
  value = var.enable_harbor_minio ? module.harbor_minio[0].nodes : {}
}

output "harbor_minio_private_ips" {
  value = var.enable_harbor_minio ? [for i in module.harbor_minio[0].instances : i.private_ip] : []
}
*/
