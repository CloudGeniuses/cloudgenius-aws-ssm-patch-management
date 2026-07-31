resource "aws_ssm_patch_baseline" "amazon_linux_2023" {
  name                                = "${var.project_name}-amazon-linux-2023-baseline"
  description                         = "CloudGenius custom baseline for Amazon Linux 2023 managed nodes"
  operating_system                    = "AMAZON_LINUX_2023"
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

resource "aws_ssmquicksetup_configuration_manager" "patch_policy" {
  name        = "${var.project_name}-quick-setup-patch-policy"
  description = "Modern AWS Systems Manager Quick Setup Patch Policy for CloudGenius managed nodes"

  configuration_definition {
    type                                     = "AWSQuickSetupType-PatchPolicy"
    local_deployment_administration_role_arn = aws_iam_role.quick_setup_administration.arn
    local_deployment_execution_role_name     = aws_iam_role.quick_setup_execution.name

    parameters = {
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
      PatchPolicyName                         = "${var.project_name}-patch-policy"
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

  tags = {
    Name = "${var.project_name}-quick-setup-patch-policy"
  }

  depends_on = [
    aws_iam_role_policy.quick_setup_administration,
    aws_iam_role_policy_attachment.quick_setup_execution,
    aws_instance.managed_node
  ]

  timeouts {
    create = "30m"
    update = "30m"
    delete = "30m"
  }
}
