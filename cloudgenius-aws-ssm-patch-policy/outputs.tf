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

output "quick_setup_patch_policy_manager_arn" {
  description = "Quick Setup configuration manager ARN."
  value       = aws_ssmquicksetup_configuration_manager.patch_policy.manager_arn
}

output "quick_setup_status_summaries" {
  description = "Quick Setup deployment and association statuses."
  value       = aws_ssmquicksetup_configuration_manager.patch_policy.status_summaries
}

output "verification_commands" {
  description = "Useful commands to verify the modern patch policy."
  value = {
    identity = "aws sts get-caller-identity"
    managers = "aws ssm-quicksetup list-configuration-managers --region ${var.aws_region}"
    nodes    = "aws ssm describe-instance-information --region ${var.aws_region}"
  }
}
