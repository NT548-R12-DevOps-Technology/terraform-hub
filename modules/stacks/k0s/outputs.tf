output "name_prefix" {
  value = local.name_prefix
}

output "vpc_id" {
  value = module.network.vpc_id
}

output "shared_peering_connection_id" {
  value = var.enable_shared_peering ? module.shared_peering[0].peering_connection_id : null
}

output "openvpn_public_ip" {
  value = var.enable_openvpn ? module.openvpn[0].public_ip : null
}

output "k0s_controller" {
  value = module.k0s.controller
}

output "k0s_workers" {
  value = module.k0s.workers
}

output "k0s_controller_private_ip" {
  value = module.k0s.controller.private_ip
}

output "k0s_workers_private_ips" {
  value = [for w in module.k0s.workers : w.private_ip]
}

output "kubernetes_alb_dns_name" {
  value = var.enable_kubernetes_alb ? module.kubernetes_alb[0].alb_dns_name : null
}
