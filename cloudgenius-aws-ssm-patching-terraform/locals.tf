locals {
  common_tags = merge(
    {
      Project     = var.project_name
      Environment = var.environment
      ManagedBy   = "Terraform"
      Owner       = "CloudGenius"
      Workload    = "EC2-SSM-Patch-Management"
    },
    var.additional_tags
  )

  instances = {
    "EC2-WEB-01" = {
      subnet = "az1"
      role   = "web"
    }
    "EC2-APP-01" = {
      subnet = "az1"
      role   = "application"
    }
    "EC2-WEB-02" = {
      subnet = "az2"
      role   = "web"
    }
    "EC2-APP-02" = {
      subnet = "az2"
      role   = "application"
    }
    "EC2-TEST-01" = {
      subnet = "az2"
      role   = "test"
    }
  }

  interface_endpoint_services = toset([
    "ssm",
    "ssmmessages",
    "ec2messages"
  ])
}
