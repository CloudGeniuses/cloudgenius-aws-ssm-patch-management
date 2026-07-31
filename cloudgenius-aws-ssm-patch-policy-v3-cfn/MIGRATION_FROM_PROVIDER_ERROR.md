# Recovery from the Terraform provider inconsistency error

The earlier package used `aws_ssmquicksetup_configuration_manager`. AWS accepted the
configuration, but the AWS provider returned an inconsistent-result error because
empty Quick Setup parameters were omitted when the resource was read back.

This version avoids that resource entirely. It deploys the official
`AWS::SSMQuickSetup::ConfigurationManager` through an `aws_cloudformation_stack`.

## Before using this package

### 1. Check whether the earlier Quick Setup manager was created

```powershell
aws ssm-quicksetup list-configuration-managers `
  --region us-east-1 `
  --query "ConfigurationManagersList[].{Name:Name,Arn:ManagerArn}" `
  --output table
```

Delete only the orphan created by the failed attempt:

```powershell
aws ssm-quicksetup delete-configuration-manager `
  --region us-east-1 `
  --manager-arn <ORPHAN-MANAGER-ARN>
```

Wait until it disappears:

```powershell
aws ssm-quicksetup list-configuration-managers --region us-east-1
```

### 2. Use a new folder and new Terraform state

Do not overwrite the old working directory. Copy `terraform.tfvars.example` to
`terraform.tfvars`, then deploy this package as a clean environment.

### 3. If intentionally repairing the old state

First check:

```powershell
terraform state list | Select-String "ssmquicksetup"
```

If the failed resource is in state, remove only that state address:

```powershell
terraform state rm aws_ssmquicksetup_configuration_manager.patch_policy
```

Then replace the Terraform files with this version and run:

```powershell
terraform init -upgrade
terraform validate
terraform plan
```

Never delete the entire state file.
