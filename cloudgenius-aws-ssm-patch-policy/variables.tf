variable "aws_region" {
  description = "AWS Region. Quick Setup Patch Policy supports us-east-1."
  type        = string
  default     = "us-east-1"

  validation {
    condition     = contains(["us-east-1", "us-east-2", "us-west-1", "us-west-2", "ca-central-1", "eu-central-1", "eu-west-1", "eu-west-2", "eu-west-3", "eu-north-1", "ap-south-1", "ap-northeast-1", "ap-northeast-2", "ap-southeast-1", "ap-southeast-2", "sa-east-1"], var.aws_region)
    error_message = "The selected Region is not currently listed as supported for Quick Setup Patch Policy."
  }
}

variable "aws_profile" {
  description = "Optional AWS CLI profile. Leave empty to use environment credentials or the default profile."
  type        = string
  default     = ""
}

variable "project_name" {
  description = "Project prefix used in resource names."
  type        = string
  default     = "cloudgenius-aws-ssm-patch"
}

variable "environment" {
  description = "Environment tag."
  type        = string
  default     = "lab"
}

variable "owner" {
  description = "Owner tag."
  type        = string
  default     = "CloudGenius"
}

variable "vpc_cidr" {
  description = "VPC CIDR."
  type        = string
  default     = "10.20.0.0/16"
}

variable "public_subnet_cidrs" {
  description = "Public subnet CIDRs."
  type        = list(string)
  default     = ["10.20.1.0/24", "10.20.2.0/24"]
}

variable "private_subnet_cidrs" {
  description = "Private subnet CIDRs."
  type        = list(string)
  default     = ["10.20.11.0/24", "10.20.12.0/24"]
}

variable "instance_count" {
  description = "Number of Amazon Linux 2023 EC2 managed nodes."
  type        = number
  default     = 5

  validation {
    condition     = var.instance_count >= 1 && var.instance_count <= 20
    error_message = "instance_count must be between 1 and 20."
  }
}

variable "instance_type" {
  description = "EC2 instance type."
  type        = string
  default     = "t3.micro"
}

variable "root_volume_size" {
  description = "Root EBS volume size in GiB."
  type        = number
  default     = 20
}

variable "patch_target_tag_key" {
  description = "Tag key used by Quick Setup to select managed nodes."
  type        = string
  default     = "PatchGroup"
}

variable "patch_target_tag_value" {
  description = "Tag value used by Quick Setup to select managed nodes."
  type        = string
  default     = "CloudGenius-Linux"
}

variable "patch_scan_schedule" {
  description = "Systems Manager cron expression for compliance scans."
  type        = string
  default     = "cron(0 1 * * ? *)"
}

variable "patch_install_schedule" {
  description = "Systems Manager cron expression for patch installation."
  type        = string
  default     = "cron(0 2 ? * SUN *)"
}

variable "patch_reboot_option" {
  description = "Reboot behavior after installation."
  type        = string
  default     = "RebootIfNeeded"

  validation {
    condition     = contains(["RebootIfNeeded", "NoReboot"], var.patch_reboot_option)
    error_message = "patch_reboot_option must be RebootIfNeeded or NoReboot."
  }
}

variable "patch_concurrency" {
  description = "Maximum concurrent patching targets. Percentage or integer string."
  type        = string
  default     = "40%"
}

variable "patch_error_threshold" {
  description = "Error threshold before the patch association stops."
  type        = string
  default     = "1"
}

variable "approve_after_days" {
  description = "Number of days after release before approved patches are installable."
  type        = number
  default     = 7
}

variable "enable_flow_logs" {
  description = "Enable VPC Flow Logs to CloudWatch Logs."
  type        = bool
  default     = true
}
