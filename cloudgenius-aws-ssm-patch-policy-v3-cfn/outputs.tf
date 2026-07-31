output "aws_account_id" {
  description = "AWS account where the package was deployed."
  value       = data.aws_caller_identity.current.account_id
}

output "aws_region" {
  description = "Deployment Region."
  value       = var.aws_region
}

output "vpc_id" {
  description = "VPC ID."
  value       = aws_vpc.main.id
}

output "private_subnet_ids" {
  description = "Private subnet IDs."
  value       = aws_subnet.private[*].id
}

output "managed_node_ids" {
  description = "EC2 managed-node IDs."
  value       = aws_instance.managed_node[*].id
}

output "custom_patch_baseline_id" {
  description = "Amazon Linux 2023 custom patch baseline ID."
  value       = aws_ssm_patch_baseline.amazon_linux_2023.id
}

output "quick_setup_cloudformation_stack_id" {
  description = "CloudFormation stack ID that manages the Quick Setup Patch Policy."
  value       = aws_cloudformation_stack.quick_setup_patch_policy.id
}

output "quick_setup_patch_policy_manager_arn" {
  description = "Quick Setup configuration manager ARN returned by CloudFormation."
  value       = aws_cloudformation_stack.quick_setup_patch_policy.outputs["ManagerArn"]
}

output "verification_commands" {
  description = "Useful commands to verify the modern patch policy."
  value = {
    identity = "aws sts get-caller-identity"
    managers = "aws ssm-quicksetup list-configuration-managers --region ${var.aws_region}"
    stack    = "aws cloudformation describe-stacks --region ${var.aws_region} --stack-name ${local.quick_setup_stack_name}"
    nodes    = "aws ssm describe-instance-information --region ${var.aws_region}"
  }
}
