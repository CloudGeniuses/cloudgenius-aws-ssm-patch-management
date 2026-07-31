resource "aws_security_group" "ec2" {
  name        = "${var.project_name}-ec2-sg"
  description = "No inbound access; outbound access for SSM and operating-system repositories"
  vpc_id      = aws_vpc.main.id

  egress {
    description = "Allow outbound connectivity"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "${var.project_name}-ec2-sg"
  }
}

resource "aws_security_group" "endpoints" {
  name        = "${var.project_name}-endpoints-sg"
  description = "HTTPS from the VPC to interface endpoints"
  vpc_id      = aws_vpc.main.id

  ingress {
    description = "HTTPS from VPC"
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = [var.vpc_cidr]
  }

  tags = {
    Name = "${var.project_name}-endpoints-sg"
  }
}
