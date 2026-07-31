resource "aws_iam_role" "ec2_ssm" {
  name = "${var.project_name}-ec2-ssm-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect = "Allow"
      Principal = {
        Service = "ec2.amazonaws.com"
      }
      Action = "sts:AssumeRole"
    }]
  })

  tags = {
    Name = "${var.project_name}-ec2-ssm-role"
  }
}

resource "aws_iam_role_policy_attachment" "ec2_ssm_core" {
  role       = aws_iam_role.ec2_ssm.name
  policy_arn = "arn:${data.aws_partition.current.partition}:iam::aws:policy/AmazonSSMManagedInstanceCore"
}

resource "aws_iam_instance_profile" "ec2_ssm" {
  name = "${var.project_name}-ec2-ssm-profile"
  role = aws_iam_role.ec2_ssm.name
}

resource "aws_iam_role" "quick_setup_administration" {
  name = "AWS-QuickSetup-PatchPolicy-LocalAdministrationRole"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect = "Allow"
      Principal = {
        Service = "cloudformation.amazonaws.com"
      }
      Action = "sts:AssumeRole"
      Condition = {
        StringEquals = {
          "aws:SourceAccount" = data.aws_caller_identity.current.account_id
        }
        ArnLike = {
          "aws:SourceArn" = "arn:${data.aws_partition.current.partition}:cloudformation:*:${data.aws_caller_identity.current.account_id}:stackset/AWS-QuickSetup-*"
        }
      }
    }]
  })

  tags = {
    Name = "AWS-QuickSetup-PatchPolicy-LocalAdministrationRole"
  }
}

resource "aws_iam_role_policy" "quick_setup_administration" {
  name = "AssumeQuickSetupPatchPolicyExecutionRole"
  role = aws_iam_role.quick_setup_administration.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect   = "Allow"
      Action   = "sts:AssumeRole"
      Resource = aws_iam_role.quick_setup_execution.arn
    }]
  })
}

resource "aws_iam_role" "quick_setup_execution" {
  name = "AWS-QuickSetup-PatchPolicy-LocalExecutionRole"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect = "Allow"
      Principal = {
        AWS = aws_iam_role.quick_setup_administration.arn
      }
      Action = "sts:AssumeRole"
    }]
  })

  tags = {
    Name = "AWS-QuickSetup-PatchPolicy-LocalExecutionRole"
  }
}

resource "aws_iam_role_policy_attachment" "quick_setup_execution" {
  role       = aws_iam_role.quick_setup_execution.name
  policy_arn = "arn:${data.aws_partition.current.partition}:iam::aws:policy/AWSQuickSetupPatchPolicyDeploymentRolePolicy"
}
