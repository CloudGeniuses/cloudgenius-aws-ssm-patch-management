$ErrorActionPreference = "Stop"

Write-Host "This will delete the Quick Setup Patch Policy and all lab infrastructure."
$confirmation = Read-Host "Type DESTROY to continue"
if ($confirmation -ne "DESTROY") {
    Write-Host "Cancelled."
    exit 0
}

terraform destroy
