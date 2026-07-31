$ErrorActionPreference = "Stop"

$region = terraform output -raw aws_region
$managerArn = terraform output -raw quick_setup_patch_policy_manager_arn

Write-Host "`nAWS identity:"
aws sts get-caller-identity

Write-Host "`nCloudFormation deployment:"
aws cloudformation describe-stacks `
  --region $region `
  --stack-name cloudgenius-modern-patch-policy `
  --query "Stacks[0].{Status:StackStatus,Reason:StackStatusReason,Outputs:Outputs}" `
  --output table

Write-Host "`nQuick Setup configuration manager:"
aws ssm-quicksetup get-configuration-manager `
  --region $region `
  --manager-arn $managerArn

Write-Host "`nManaged nodes:"
aws ssm describe-instance-information `
  --region $region `
  --query "InstanceInformationList[].{InstanceId:InstanceId,PingStatus:PingStatus,Platform:PlatformName,AgentVersion:AgentVersion}" `
  --output table

Write-Host "`nCustom patch baseline:"
$baselineId = terraform output -raw custom_patch_baseline_id
aws ssm get-patch-baseline `
  --region $region `
  --baseline-id $baselineId
