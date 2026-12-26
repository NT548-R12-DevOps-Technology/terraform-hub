resource "local_file" "kubernetes_inventory" {
  filename = "${var.ansible_inventory_dir}/kubernetes.ini"

  content = <<-EOF
[k0s_controller]
controller ansible_host=${module.stack.k0s_controller.private_ip} ansible_user=ubuntu

[k0s_workers]
%{for idx, inst in module.stack.k0s_workers~}
worker-${idx + 1} ansible_host=${inst.private_ip} ansible_user=ubuntu
%{endfor~}

[k0s_cluster:children]
k0s_controller
k0s_workers
EOF
}

resource "local_file" "openvpn_inventory" {
  count    = var.enable_openvpn ? 1 : 0
  filename = "${var.ansible_inventory_dir}/openvpn.ini"

  content = <<-EOF
[openvpn]
vpn ansible_host=${module.stack.openvpn_public_ip} ansible_user=ubuntu

[openvpn:vars]
vpc_network=${cidrhost(var.vpc_cidr, 0)}
vpc_netmask=${cidrnetmask(var.vpc_cidr)}
openvpn_enable_nat=false
EOF
}
