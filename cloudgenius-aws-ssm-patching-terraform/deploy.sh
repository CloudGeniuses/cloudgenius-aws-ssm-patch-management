#!/usr/bin/env bash
set -euo pipefail

terraform version
aws --version
aws sts get-caller-identity

if [[ ! -f terraform.tfvars ]]; then
  cp terraform.tfvars.example terraform.tfvars
  echo "Created terraform.tfvars from the example file."
fi

terraform init -upgrade
terraform fmt -recursive
terraform validate
terraform plan -out=cloudgenius.tfplan
terraform apply cloudgenius.tfplan
terraform output
