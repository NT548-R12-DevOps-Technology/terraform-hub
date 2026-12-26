resource "aws_vpc_peering_connection" "this" {
  vpc_id      = var.env_vpc_id
  peer_vpc_id = var.shared_vpc_id
  auto_accept = true

  tags = {
    Name = "${var.name_prefix}-to-shared-peering"
  }
}

resource "aws_route" "env_private_to_shared" {
  route_table_id            = var.env_private_route_table_id
  destination_cidr_block    = var.shared_vpc_cidr
  vpc_peering_connection_id = aws_vpc_peering_connection.this.id
}

resource "aws_route" "shared_private_to_env" {
  route_table_id            = var.shared_private_route_table_id
  destination_cidr_block    = var.env_vpc_cidr
  vpc_peering_connection_id = aws_vpc_peering_connection.this.id
}

resource "aws_route" "shared_public_to_env" {
  count                     = var.shared_public_route_table_id != null ? 1 : 0
  route_table_id            = var.shared_public_route_table_id
  destination_cidr_block    = var.env_vpc_cidr
  vpc_peering_connection_id = aws_vpc_peering_connection.this.id
}
