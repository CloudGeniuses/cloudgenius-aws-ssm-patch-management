# CloudGenius AWS Systems Manager Modern Patch Policy

This package deploys a complete AWS lab using the **modern Systems Manager Quick Setup Patch Policy**.

The Quick Setup configuration manager is deployed through the official CloudFormation
resource `AWS::SSMQuickSetup::ConfigurationManager`, managed by Terraform's mature
`aws_cloudformation_stack` resource. This deliberately avoids the AWS provider
read-after-create inconsistency encountered with
`aws_ssmquicksetup_configuration_manager`.

It contains **no traditional Patch Group or Maintenance Window scheduling resources**.

## What it creates

- VPC spanning two Availability Zones
- Two public and two private subnets
- Internet Gateway and one NAT Gateway
- SSM, `ssmmessages`, and `ec2messages` interface endpoints
- S3 gateway endpoint
- Five private Amazon Linux 2023 EC2 instances
- EC2 IAM role with `AmazonSSMManagedInstanceCore`
- Custom Amazon Linux 2023 patch baseline
- Quick Setup Patch Policy configuration manager deployed through CloudFormation
- Required Quick Setup local administration and execution roles
- VPC Flow Logs, enabled by default

## Prerequisites

- Terraform 1.8 or newer
- AWS CLI v2
- AWS credentials with administrator-level permissions for this lab
- An AWS account allowed to launch EC2 and NAT Gateway resources
- `us-east-1` enabled for the account
- Sufficient EC2 quota
- No existing IAM roles with these exact names unless they are already compatible:
  - `AWS-QuickSetup-PatchPolicy-LocalAdministrationRole`
  - `AWS-QuickSetup-PatchPolicy-LocalExecutionRole`

Quick Setup uses CloudFormation behind the scenes. Creation can take several minutes after Terraform creates the configuration manager.

## Fresh deployment

PowerShell:

```powershell
Copy-Item terraform.tfvars.example terraform.tfvars
terraform init -upgrade
terraform fmt -recursive
terraform validate
terraform plan -out cloudgenius-patch-policy.tfplan
terraform apply cloudgenius-patch-policy.tfplan
.\verify.ps1
```

Bash:

```bash
cp terraform.tfvars.example terraform.tfvars
chmod +x deploy.sh destroy.sh verify.sh
./deploy.sh
./verify.sh
```

## Migrating from the previous classic package

Do not copy this package over the directory that contains your existing state.

Use this package in a **new directory with new Terraform state**. Destroy the previous classic environment only after this modern environment reaches a successful Quick Setup status. This prevents Terraform from deleting the working Maintenance Windows before the new policy is healthy.

If you intentionally reuse the old state, Terraform will plan to remove the classic resources and create the Quick Setup policy. Review that plan carefully.

## Where it appears in AWS

After `terraform apply`:

1. Open **AWS Systems Manager**.
2. Select **Quick Setup**.
3. Open **Configurations**.
4. Select the configuration ending in `quick-setup-patch-policy`.
5. Confirm deployment and association status are successful.
6. Open **Patch Manager** to review policy and compliance information.

## Verification commands

```powershell
terraform output
aws ssm-quicksetup list-configuration-managers --region us-east-1
aws ssm describe-instance-information --region us-east-1
```

## Important behavior

- Scan runs daily at 01:00 UTC.
- Installation runs Sundays at 02:00 UTC.
- New targets wait until the first installation interval.
- Instances are selected through `PatchGroup=CloudGenius-Linux`.
- Quick Setup is allowed to attach its required patch-policy IAM permissions to the existing instance profile.
- The custom baseline approves Security and Bugfix updates after seven days.
- Quick Setup creates its own supporting CloudFormation resources and patch-policy S3 bucket.
- Custom baseline updates can take time to synchronize into Quick Setup.
- NAT Gateway and interface endpoints incur AWS charges.

## Safe cleanup

```powershell
.\destroy.ps1
```

Quick Setup deletion can take several minutes because its CloudFormation resources must be removed first.


## Provider reliability design

This version does not declare `aws_ssmquicksetup_configuration_manager`.
The direct provider resource can fail after AWS has accepted the configuration when
the API omits empty optional parameters during read-back. Instead, Terraform manages
an `aws_cloudformation_stack`, and CloudFormation manages the Quick Setup resource.

This removes the specific provider inconsistency shown in the earlier deployment.
AWS account permissions, quotas, service availability, and eventual CloudFormation
deployment status still must be verified in the target account.
