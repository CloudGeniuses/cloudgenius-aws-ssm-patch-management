$ErrorActionPreference = "Stop"

Write-Host "Formatting Terraform files..."
terraform fmt -recursive

Write-Host "Initializing Terraform..."
terraform init -upgrade

Write-Host "Validating Terraform..."
terraform validate

Write-Host "Creating execution plan..."
terraform plan -out="cloudgenius-patch-policy.tfplan"

Write-Host ""
Write-Host "Review the plan above. Press Enter to apply, or Ctrl+C to cancel."
Read-Host

terraform apply "cloudgenius-patch-policy.tfplan"

Write-Host ""
Write-Host "Deployment complete. Quick Setup can take several minutes to finish its CloudFormation deployment."
terraform output
