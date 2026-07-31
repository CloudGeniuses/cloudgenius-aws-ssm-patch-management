resource "aws_security_group" "managed_instances" {
  name        = "${var.project_name}-managed-instances-sg"
  description = "No inbound access; controlled outbound access for SSM and patch repositories"
  vpc_id      = aws_vpc.cloudgenius.id

  tags = {
    Name = "${var.project_name}-managed-instances-sg"
  }
}

resource "aws_vpc_security_group_egress_rule" "instances_https" {
  security_group_id = aws_security_group.managed_instances.id
  description       = "HTTPS to AWS services and patch repositories"
  cidr_ipv4         = "0.0.0.0/0"
  from_port         = 443
  to_port           = 443
  ip_protocol       = "tcp"
}

resource "aws_vpc_security_group_egress_rule" "instances_http" {
  security_group_id = aws_security_group.managed_instances.id
  description       = "HTTP to operating-system repositories when required"
  cidr_ipv4         = "0.0.0.0/0"
  from_port         = 80
  to_port           = 80
  ip_protocol       = "tcp"
}

resource "aws_vpc_security_group_egress_rule" "instances_dns_udp" {
  security_group_id = aws_security_group.managed_instances.id
  description       = "DNS over UDP within the VPC"
  cidr_ipv4         = var.vpc_cidr
  from_port         = 53
  to_port           = 53
  ip_protocol       = "udp"
}

resource "aws_vpc_security_group_egress_rule" "instances_dns_tcp" {
  security_group_id = aws_security_group.managed_instances.id
  description       = "DNS over TCP within the VPC"
  cidr_ipv4         = var.vpc_cidr
  from_port         = 53
  to_port           = 53
  ip_protocol       = "tcp"
}

resource "aws_security_group" "vpc_endpoints" {
  name        = "${var.project_name}-endpoints-sg"
  description = "Allow HTTPS from CloudGenius managed EC2 instances to interface endpoints"
  vpc_id      = aws_vpc.cloudgenius.id

  tags = {
    Name = "${var.project_name}-endpoints-sg"
  }
}

resource "aws_vpc_security_group_ingress_rule" "endpoints_https" {
  security_group_id            = aws_security_group.vpc_endpoints.id
  description                  = "HTTPS from managed EC2 instances"
  referenced_security_group_id = aws_security_group.managed_instances.id
  from_port                    = 443
  to_port                      = 443
  ip_protocol                  = "tcp"
}

resource "aws_vpc_security_group_egress_rule" "endpoints_all" {
  security_group_id = aws_security_group.vpc_endpoints.id
  description       = "Allow endpoint response traffic"
  cidr_ipv4         = "0.0.0.0/0"
  ip_protocol       = "-1"
}
