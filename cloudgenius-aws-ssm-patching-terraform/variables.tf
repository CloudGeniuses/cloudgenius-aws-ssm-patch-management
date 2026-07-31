variable "aws_region" {
  description = "AWS Region in which to deploy the environment."
  type        = string
  default     = "us-east-1"
}

variable "project_name" {
  description = "Project name used in resource names and tags."
  type        = string
  default     = "cloudgenius-ssm-patching"
}

variable "environment" {
  description = "Environment name used in tags."
  type        = string
  default     = "lab"
}

variable "vpc_cidr" {
  description = "CIDR block for the VPC."
  type        = string
  default     = "10.20.0.0/16"
}

variable "public_subnet_az1_cidr" {
  description = "CIDR for the public subnet in Availability Zone 1."
  type        = string
  default     = "10.20.1.0/24"
}

variable "public_subnet_az2_cidr" {
  description = "CIDR for the public subnet in Availability Zone 2."
  type        = string
  default     = "10.20.2.0/24"
}

variable "private_subnet_az1_cidr" {
  description = "CIDR for the private subnet in Availability Zone 1."
  type        = string
  default     = "10.20.11.0/24"
}

variable "private_subnet_az2_cidr" {
  description = "CIDR for the private subnet in Availability Zone 2."
  type        = string
  default     = "10.20.12.0/24"
}

variable "instance_type" {
  description = "EC2 instance type for the managed nodes."
  type        = string
  default     = "t3.micro"
}

variable "root_volume_size" {
  description = "Root EBS volume size in GiB."
  type        = number
  default     = 20
}

variable "enable_nat_gateway" {
  description = "Create a NAT Gateway for outbound access to operating-system repositories."
  type        = bool
  default     = true
}

variable "enable_vpc_flow_logs" {
  description = "Enable VPC Flow Logs to CloudWatch Logs."
  type        = bool
  default     = true
}

variable "flow_log_retention_days" {
  description = "CloudWatch Logs retention period for VPC Flow Logs."
  type        = number
  default     = 30
}

variable "patch_scan_schedule" {
  description = "Maintenance Window schedule for patch scans. Times are UTC."
  type        = string
  default     = "cron(0 2 ? * SAT *)"
}

variable "patch_install_schedule" {
  description = "Maintenance Window schedule for patch installation. Times are UTC."
  type        = string
  default     = "cron(0 3 ? * SUN *)"
}

variable "patch_reboot_option" {
  description = "Reboot behavior after patch installation."
  type        = string
  default     = "RebootIfNeeded"

  validation {
    condition     = contains(["RebootIfNeeded", "NoReboot"], var.patch_reboot_option)
    error_message = "patch_reboot_option must be RebootIfNeeded or NoReboot."
  }
}

variable "additional_tags" {
  description = "Additional tags to apply to all resources."
  type        = map(string)
  default     = {}
}
