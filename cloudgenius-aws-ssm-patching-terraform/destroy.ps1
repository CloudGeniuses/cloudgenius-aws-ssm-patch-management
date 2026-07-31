$ErrorActionPreference = "Stop"

aws sts get-caller-identity | Out-Host
terraform init
terraform destroy
