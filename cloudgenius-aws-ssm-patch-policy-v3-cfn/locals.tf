locals {
  azs = slice(data.aws_availability_zones.available.names, 0, 2)

  common_name = lower(var.project_name)

  default_patch_baselines = {
    for baseline in data.aws_ssm_patch_baselines.aws_defaults.baseline_identities :
    baseline.operating_system => {
      value       = baseline.baseline_id
      label       = baseline.baseline_name
      description = baseline.baseline_description
      disabled    = !baseline.default_baseline
    }
  }

  selected_patch_baselines = merge(
    local.default_patch_baselines,
    {
      AMAZON_LINUX_2023 = {
        value       = aws_ssm_patch_baseline.amazon_linux_2023.id
        label       = aws_ssm_patch_baseline.amazon_linux_2023.name
        description = aws_ssm_patch_baseline.amazon_linux_2023.description
        disabled    = false
      }
    }
  )
}
