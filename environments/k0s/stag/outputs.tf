output "name_prefix" {
  value = module.stack.name_prefix
}

output "vpc_id" {
  value = module.stack.vpc_id
}

output "shared_peering_connection_id" {
  value = module.stack.shared_peering_connection_id
}

output "openvpn_public_ip" {
  value = module.stack.openvpn_public_ip
}

output "k0s_controller_private_ip" {
  value = module.stack.k0s_controller_private_ip
}

output "k0s_workers_private_ips" {
  value = module.stack.k0s_workers_private_ips
}

output "kubernetes_alb_dns_name" {
  value = module.stack.kubernetes_alb_dns_name
}
