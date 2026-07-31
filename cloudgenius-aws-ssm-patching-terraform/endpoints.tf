resource "aws_vpc_endpoint" "interface" {
  for_each = local.interface_endpoint_services

  vpc_id              = aws_vpc.cloudgenius.id
  service_name        = "com.amazonaws.${var.aws_region}.${each.value}"
  vpc_endpoint_type   = "Interface"
  private_dns_enabled = true
  subnet_ids          = [aws_subnet.private_az1.id, aws_subnet.private_az2.id]
  security_group_ids  = [aws_security_group.vpc_endpoints.id]

  tags = {
    Name    = "${var.project_name}-${each.value}-endpoint"
    Service = each.value
  }
}

resource "aws_vpc_endpoint" "s3" {
  vpc_id            = aws_vpc.cloudgenius.id
  service_name      = "com.amazonaws.${var.aws_region}.s3"
  vpc_endpoint_type = "Gateway"
  route_table_ids   = [aws_route_table.private_az1.id, aws_route_table.private_az2.id]

  tags = {
    Name    = "${var.project_name}-s3-endpoint"
    Service = "s3"
  }
}
