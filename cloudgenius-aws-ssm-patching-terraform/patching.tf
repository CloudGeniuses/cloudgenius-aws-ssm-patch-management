resource "aws_ssm_patch_baseline" "amazon_linux" {
  name             = "${var.project_name}-amazon-linux-baseline"
  description      = "CloudGenius baseline for Amazon Linux managed nodes"
  operating_system = "AMAZON_LINUX_2023"
  approved_patches_enable_non_security = false

  approval_rule {
    approve_after_days = 7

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
    Name = "${var.project_name}-amazon-linux-baseline"
  }
}

resource "aws_ssm_patch_group" "linux" {
  baseline_id = aws_ssm_patch_baseline.amazon_linux.id
  patch_group = "CloudGenius-Linux"
}

resource "aws_ssm_maintenance_window" "scan" {
  name                       = "${var.project_name}-patch-scan"
  description                = "Weekly patch compliance scan for CloudGenius EC2 instances"
  schedule                   = var.patch_scan_schedule
  duration                   = 2
  cutoff                     = 1
  allow_unassociated_targets = false

  tags = {
    Name = "${var.project_name}-patch-scan"
  }
}

resource "aws_ssm_maintenance_window_target" "scan" {
  window_id     = aws_ssm_maintenance_window.scan.id
  name          = "CloudGenius-Linux-Scan-Targets"
  description   = "Targets instances tagged with PatchGroup=CloudGenius-Linux"
  resource_type = "INSTANCE"

  targets {
    key    = "tag:PatchGroup"
    values = ["CloudGenius-Linux"]
  }
}

resource "aws_ssm_maintenance_window_task" "scan" {
  window_id        = aws_ssm_maintenance_window.scan.id
  name             = "Scan-CloudGenius-Linux"
  description      = "Run AWS-RunPatchBaseline in Scan mode"
  task_type        = "RUN_COMMAND"
  task_arn         = "AWS-RunPatchBaseline"
  priority         = 1
  max_concurrency  = "50%"
  max_errors       = "1"
  service_role_arn = aws_iam_role.maintenance_window.arn

  targets {
    key    = "WindowTargetIds"
    values = [aws_ssm_maintenance_window_target.scan.id]
  }

  task_invocation_parameters {
    run_command_parameters {
      timeout_seconds = 3600

      parameter {
        name   = "Operation"
        values = ["Scan"]
      }

      parameter {
        name   = "RebootOption"
        values = ["NoReboot"]
      }
    }
  }
}

resource "aws_ssm_maintenance_window" "install" {
  name                       = "${var.project_name}-patch-install"
  description                = "Weekly approved patch installation for CloudGenius EC2 instances"
  schedule                   = var.patch_install_schedule
  duration                   = 3
  cutoff                     = 1
  allow_unassociated_targets = false

  tags = {
    Name = "${var.project_name}-patch-install"
  }
}

resource "aws_ssm_maintenance_window_target" "install" {
  window_id     = aws_ssm_maintenance_window.install.id
  name          = "CloudGenius-Linux-Install-Targets"
  description   = "Targets instances tagged with PatchGroup=CloudGenius-Linux"
  resource_type = "INSTANCE"

  targets {
    key    = "tag:PatchGroup"
    values = ["CloudGenius-Linux"]
  }
}

resource "aws_ssm_maintenance_window_task" "install" {
  window_id        = aws_ssm_maintenance_window.install.id
  name             = "Install-CloudGenius-Linux"
  description      = "Run AWS-RunPatchBaseline in Install mode"
  task_type        = "RUN_COMMAND"
  task_arn         = "AWS-RunPatchBaseline"
  priority         = 1
  max_concurrency  = "40%"
  max_errors       = "1"
  service_role_arn = aws_iam_role.maintenance_window.arn

  targets {
    key    = "WindowTargetIds"
    values = [aws_ssm_maintenance_window_target.install.id]
  }

  task_invocation_parameters {
    run_command_parameters {
      timeout_seconds = 7200

      parameter {
        name   = "Operation"
        values = ["Install"]
      }

      parameter {
        name   = "RebootOption"
        values = [var.patch_reboot_option]
      }
    }
  }
}
