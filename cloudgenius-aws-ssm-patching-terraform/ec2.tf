resource "aws_instance" "managed" {
  for_each = local.instances

  ami                    = data.aws_ami.amazon_linux_2023.id
  instance_type          = var.instance_type
  subnet_id              = each.value.subnet == "az1" ? aws_subnet.private_az1.id : aws_subnet.private_az2.id
  vpc_security_group_ids = [aws_security_group.managed_instances.id]
  iam_instance_profile   = aws_iam_instance_profile.ec2_ssm.name

  associate_public_ip_address = false
  monitoring                  = true
  ebs_optimized               = true

  metadata_options {
    http_endpoint               = "enabled"
    http_tokens                 = "required"
    http_put_response_hop_limit = 1
    instance_metadata_tags      = "enabled"
  }

  root_block_device {
    encrypted   = true
    volume_type = "gp3"
    volume_size = var.root_volume_size

    tags = {
      Name = "${each.key}-root"
    }
  }

  user_data = <<-USERDATA
    #!/bin/bash
    set -euo pipefail
    systemctl enable amazon-ssm-agent
    systemctl restart amazon-ssm-agent
  USERDATA

  tags = {
    Name       = each.key
    Role       = each.value.role
    PatchGroup = "CloudGenius-Linux"
    OS         = "AmazonLinux2023"
  }

  depends_on = [
    aws_iam_role_policy_attachment.ssm_core,
    aws_vpc_endpoint.interface
  ]
}
