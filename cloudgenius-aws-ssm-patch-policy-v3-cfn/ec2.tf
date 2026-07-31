resource "aws_instance" "managed_node" {
  count = var.instance_count

  ami                         = data.aws_ssm_parameter.amazon_linux_2023_ami.value
  instance_type               = var.instance_type
  subnet_id                   = aws_subnet.private[count.index % length(aws_subnet.private)].id
  vpc_security_group_ids      = [aws_security_group.ec2.id]
  iam_instance_profile        = aws_iam_instance_profile.ec2_ssm.name
  associate_public_ip_address = false
  monitoring                  = true
  ebs_optimized               = true

  metadata_options {
    http_endpoint               = "enabled"
    http_tokens                 = "required"
    http_put_response_hop_limit = 1
  }

  root_block_device {
    volume_type           = "gp3"
    volume_size           = var.root_volume_size
    encrypted             = true
    delete_on_termination = true
  }

  user_data = <<-USERDATA
    #!/bin/bash
    set -euo pipefail
    systemctl enable amazon-ssm-agent
    systemctl restart amazon-ssm-agent
  USERDATA

  tags = {
    Name                       = format("%s-node-%02d", var.project_name, count.index + 1)
    (var.patch_target_tag_key) = var.patch_target_tag_value
    OperatingSystem            = "AmazonLinux2023"
  }

  depends_on = [
    aws_route.private_nat,
    aws_vpc_endpoint.ssm,
    aws_vpc_endpoint.ssmmessages,
    aws_vpc_endpoint.ec2messages,
    aws_vpc_endpoint.s3
  ]
}
