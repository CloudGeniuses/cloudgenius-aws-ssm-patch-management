$ErrorActionPreference = "Stop"

Write-Host "Checking prerequisites..." -ForegroundColor Cyan
terraform version | Out-Host
aws --version | Out-Host
aws sts get-caller-identity | Out-Host

if (-not (Test-Path "terraform.tfvars")) {
    Copy-Item "terraform.tfvars.example" "terraform.tfvars"
    Write-Host "Created terraform.tfvars from the example file." -ForegroundColor Yellow
}

terraform init -upgrade
terraform fmt -recursive
terraform validate
terraform plan -out="cloudgenius.tfplan"

Write-Host "Review the plan above. Applying the saved plan..." -ForegroundColor Cyan
terraform apply "cloudgenius.tfplan"
terraform output
