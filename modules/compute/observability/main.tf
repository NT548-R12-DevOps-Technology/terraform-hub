resource "aws_instance" "observability_node" {
  for_each               = var.nodes
  ami                    = var.ami
  instance_type          = coalesce(each.value.instance_type, var.instance_type)
  subnet_id              = var.subnet_ids[each.value.subnet_index]
  private_ip             = each.value.private_ip
  key_name               = var.key_name
  vpc_security_group_ids = [var.observability_sg_id]

  root_block_device {
    volume_size = coalesce(each.value.root_volume_size, var.root_volume_size)
  }

  tags = {
    Name = var.name_prefix != "" ? "${var.name_prefix}-${each.key}" : each.key
  }
}

moved {
  from = aws_instance.observability_node["prometheus"]
  to   = aws_instance.observability_node["obser_01"]
}

moved {
  from = aws_instance.observability_node["loki"]
  to   = aws_instance.observability_node["obser_02"]
}
