#!/usr/bin/env bash
set -euo pipefail

terraform fmt -recursive
terraform init -upgrade
terraform validate
terraform plan -out=cloudgenius-patch-policy.tfplan

read -r -p "Review the plan. Press Enter to apply or Ctrl+C to cancel. "
terraform apply cloudgenius-patch-policy.tfplan
terraform output
