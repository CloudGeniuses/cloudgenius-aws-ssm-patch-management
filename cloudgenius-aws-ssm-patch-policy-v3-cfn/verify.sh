#!/usr/bin/env bash
set -euo pipefail

region="$(terraform output -raw aws_region)"
manager_arn="$(terraform output -raw quick_setup_patch_policy_manager_arn)"
baseline_id="$(terraform output -raw custom_patch_baseline_id)"

aws sts get-caller-identity
aws cloudformation describe-stacks \
  --region "$region" \
  --stack-name cloudgenius-modern-patch-policy
aws ssm-quicksetup get-configuration-manager \
  --region "$region" \
  --manager-arn "$manager_arn"
aws ssm describe-instance-information \
  --region "$region" \
  --query 'InstanceInformationList[].{InstanceId:InstanceId,PingStatus:PingStatus,Platform:PlatformName,AgentVersion:AgentVersion}' \
  --output table
aws ssm get-patch-baseline \
  --region "$region" \
  --baseline-id "$baseline_id"
