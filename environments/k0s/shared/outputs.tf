output "name_prefix" {
  value = module.stack.name_prefix
}

output "vpc_id" {
  value = module.stack.vpc_id
}

output "vpc_cidr" {
  value = module.stack.vpc_cidr
}

output "public_route_table_id" {
  value = module.stack.public_route_table_id
}

output "private_route_table_id" {
  value = module.stack.private_route_table_id
}

output "openvpn_public_ip" {
  value = module.stack.openvpn_public_ip
}

output "observability_private_ips" {
  value = module.stack.observability_private_ips
}

/* Temporarily disabled: Harbor + MinIO commented out.
output "harbor_minio_private_ips" {
  value = module.stack.harbor_minio_private_ips
}
*/
