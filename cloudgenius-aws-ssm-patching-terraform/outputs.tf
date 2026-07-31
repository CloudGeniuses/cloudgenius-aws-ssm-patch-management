output "vpc_id" {
  description = "ID of the CloudGenius VPC."
  value       = aws_vpc.cloudgenius.id
}

output "availability_zones" {
  description = "Availability Zones used by the deployment."
  value       = [data.aws_availability_zones.available.names[0], data.aws_availability_zones.available.names[1]]
}

output "public_subnet_ids" {
  description = "Public subnet IDs."
  value       = [aws_subnet.public_az1.id, aws_subnet.public_az2.id]
}

output "private_subnet_ids" {
  description = "Private subnet IDs."
  value       = [aws_subnet.private_az1.id, aws_subnet.private_az2.id]
}

output "nat_gateway_id" {
  description = "NAT Gateway ID, or null when disabled."
  value       = try(aws_nat_gateway.cloudgenius[0].id, null)
}

output "instance_ids" {
  description = "Map of EC2 instance names to IDs."
  value       = { for name, instance in aws_instance.managed : name => instance.id }
}

output "instance_private_ips" {
  description = "Map of EC2 instance names to private IP addresses."
  value       = { for name, instance in aws_instance.managed : name => instance.private_ip }
}

output "ssm_interface_endpoint_ids" {
  description = "Map of Systems Manager endpoint service names to endpoint IDs."
  value       = { for service, endpoint in aws_vpc_endpoint.interface : service => endpoint.id }
}

output "s3_gateway_endpoint_id" {
  description = "S3 Gateway Endpoint ID."
  value       = aws_vpc_endpoint.s3.id
}

output "patch_baseline_id" {
  description = "Custom Amazon Linux 2023 patch baseline ID."
  value       = aws_ssm_patch_baseline.amazon_linux.id
}

output "patch_scan_maintenance_window_id" {
  description = "Patch scan Maintenance Window ID."
  value       = aws_ssm_maintenance_window.scan.id
}

output "patch_install_maintenance_window_id" {
  description = "Patch installation Maintenance Window ID."
  value       = aws_ssm_maintenance_window.install.id
}

output "session_manager_commands" {
  description = "AWS CLI commands for starting Session Manager sessions."
  value = {
    for name, instance in aws_instance.managed :
    name => "aws ssm start-session --region ${var.aws_region} --target ${instance.id}"
  }
}
