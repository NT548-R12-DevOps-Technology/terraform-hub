locals {
  openvpn_extra_routes = [
    for cidr in var.allowed_workload_cidrs : {
      network = cidrhost(cidr, 0)
      netmask = cidrnetmask(cidr)
    }
  ]
}

resource "local_file" "observability_inventory" {
  filename = "${var.ansible_inventory_dir}/observability.ini"

  content = <<-EOF
[monitoring]
obser-1 ansible_host=${module.stack.observability_nodes["monitoring"].private_ip} ansible_user=ubuntu

[logging]
obser-1 ansible_host=${module.stack.observability_nodes["monitoring"].private_ip} ansible_user=ubuntu

[all:vars]
loki_host=${module.stack.observability_nodes["monitoring"].private_ip}
EOF
}

resource "local_file" "openvpn_inventory" {
  filename = "${var.ansible_inventory_dir}/openvpn.ini"

  content = <<-EOF
[openvpn]
vpn ansible_host=${module.stack.openvpn_public_ip} ansible_user=ubuntu

[openvpn:vars]
vpc_network=${cidrhost(var.vpc_cidr, 0)}
vpc_netmask=${cidrnetmask(var.vpc_cidr)}
openvpn_enable_nat=true
openvpn_extra_routes=${jsonencode(local.openvpn_extra_routes)}
EOF
}

/* Temporarily disabled: Harbor + MinIO commented out.
resource "local_file" "harbor_minio_inventory" {
  count    = var.enable_harbor_minio ? 1 : 0
  filename = "${var.ansible_inventory_dir}/harbor_minio.ini"

  content = <<-EOF
[minio]
%{for name, inst in module.stack.harbor_minio_nodes~}
minio-1 ansible_host=${inst.private_ip} ansible_user=ubuntu
%{endfor~}

[harbor]
%{for name, inst in module.stack.harbor_minio_nodes~}
harbor-1 ansible_host=${inst.private_ip} ansible_user=ubuntu
%{endfor~}

%{if length(module.stack.harbor_minio_private_ips) > 0~}
[all:vars]
minio_api_url=http://${module.stack.harbor_minio_private_ips[0]}:9000
minio_console_url=http://${module.stack.harbor_minio_private_ips[0]}:9001
%{endif~}
EOF
}
*/
