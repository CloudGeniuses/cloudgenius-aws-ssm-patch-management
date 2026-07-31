resource "aws_ssm_patch_baseline" "amazon_linux_2023" {
  name                                 = "${var.project_name}-amazon-linux-2023-baseline"
  description                          = "CloudGenius custom baseline for Amazon Linux 2023 managed nodes"
  operating_system                     = "AMAZON_LINUX_2023"
  approved_patches_enable_non_security = false

  approval_rule {
    approve_after_days = var.approve_after_days

    patch_filter {
      key    = "CLASSIFICATION"
      values = ["Security", "Bugfix"]
    }

    patch_filter {
      key    = "SEVERITY"
      values = ["Critical", "Important", "Medium", "Low"]
    }
  }

  tags = {
    Name = "${var.project_name}-amazon-linux-2023-baseline"
  }
}

locals {
  quick_setup_manager_name = "CloudGenius-Modern-Patch-Policy"
  quick_setup_stack_name   = "cloudgenius-modern-patch-policy"

  quick_setup_template = {
    AWSTemplateFormatVersion = "2010-09-09"
    Description              = "CloudGenius modern Systems Manager Quick Setup Patch Policy"

    Resources = {
      PatchPolicyConfigurationManager = {
        Type = "AWS::SSMQuickSetup::ConfigurationManager"
        Properties = {
          Name        = local.quick_setup_manager_name
          Description = "Modern Quick Setup patch policy for CloudGenius Amazon Linux 2023 managed nodes"

          ConfigurationDefinitions = [
            {
              Type                                 = "AWSQuickSetupType-PatchPolicy"
              LocalDeploymentAdministrationRoleArn = aws_iam_role.quick_setup_administration.arn
              LocalDeploymentExecutionRoleName     = aws_iam_role.quick_setup_execution.name

              Parameters = {
                ConfigurationOptionsInstallNextInterval = "true"
                ConfigurationOptionsInstallValue        = var.patch_install_schedule
                ConfigurationOptionsPatchOperation      = "ScanAndInstall"
                ConfigurationOptionsScanNextInterval    = "false"
                ConfigurationOptionsScanValue           = var.patch_scan_schedule
                HasDeletedBaseline                      = "false"
                IsPolicyAttachAllowed                   = "true"
                OutputBucketRegion                      = ""
                OutputLogEnableS3                       = "false"
                OutputS3BucketName                      = ""
                OutputS3KeyPrefix                       = ""
                PatchBaselineRegion                     = var.aws_region
                PatchBaselineUseDefault                 = "custom"
                PatchPolicyName                         = "CloudGenius-AL2023-Patch-Policy"
                RateControlConcurrency                  = var.patch_concurrency
                RateControlErrorThreshold               = var.patch_error_threshold
                RebootOption                            = var.patch_reboot_option
                ResourceGroupName                       = ""
                SelectedPatchBaselines                  = jsonencode(local.selected_patch_baselines)
                TargetAccounts                          = data.aws_caller_identity.current.account_id
                TargetInstances                         = ""
                TargetRegions                           = var.aws_region
                TargetTagKey                            = var.patch_target_tag_key
                TargetTagValue                          = var.patch_target_tag_value
                TargetType                              = "Tags"
              }
            }
          ]

          Tags = {
            Name      = local.quick_setup_manager_name
            ManagedBy = "Terraform-CloudFormation"
          }
        }
      }
    }

    Outputs = {
      ManagerArn = {
        Description = "ARN of the Systems Manager Quick Setup configuration manager"
        Value = {
          "Fn::GetAtt" = [
            "PatchPolicyConfigurationManager",
            "ManagerArn"
          ]
        }
      }
    }
  }
}

resource "aws_cloudformation_stack" "quick_setup_patch_policy" {
  name          = local.quick_setup_stack_name
  description   = "Deploys the modern Systems Manager Quick Setup Patch Policy without using the affected Terraform Quick Setup resource"
  template_body = jsonencode(local.quick_setup_template)

  on_failure         = "DELETE"
  timeout_in_minutes = 45

  tags = {
    Name = local.quick_setup_stack_name
  }

  depends_on = [
    aws_iam_role_policy.quick_setup_administration,
    aws_iam_role_policy_attachment.quick_setup_execution,
    aws_instance.managed_node,
    aws_ssm_patch_baseline.amazon_linux_2023
  ]
}
