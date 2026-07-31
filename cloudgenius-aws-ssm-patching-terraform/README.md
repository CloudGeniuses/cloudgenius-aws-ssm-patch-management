# CloudGenius AWS Systems Manager Patch Management Lab

This Terraform package deploys a complete two-Availability-Zone VPC and five private Amazon Linux 2023 EC2 instances in `us-east-1` for AWS Systems Manager and Patch Manager training.

## Architecture

- VPC: `10.20.0.0/16`
- Public subnet AZ1: `10.20.1.0/24`
- Public subnet AZ2: `10.20.2.0/24`
- Private subnet AZ1: `10.20.11.0/24`
- Private subnet AZ2: `10.20.12.0/24`
- Internet Gateway
- One NAT Gateway in public AZ1 for lab cost control
- Systems Manager interface endpoints: `ssm`, `ssmmessages`, `ec2messages`
- S3 Gateway Endpoint
- Five private EC2 instances with no public IP addresses
- No inbound security-group rules on the instances
- IAM instance profile with `AmazonSSMManagedInstanceCore`
- IMDSv2 required
- Encrypted gp3 EBS root volumes
- VPC Flow Logs to CloudWatch Logs
- Custom Amazon Linux 2023 patch baseline
- Weekly patch scan and installation Maintenance Windows
- Session Manager access instead of SSH

## EC2 layout

| Instance | Subnet |
|---|---|
| EC2-WEB-01 | Private AZ1 |
| EC2-APP-01 | Private AZ1 |
| EC2-WEB-02 | Private AZ2 |
| EC2-APP-02 | Private AZ2 |
| EC2-TEST-01 | Private AZ2 |

## Prerequisites

1. Terraform 1.8 or later.
2. An AWS account and credentials with permission to create VPC, EC2, IAM, CloudWatch Logs, and Systems Manager resources.
3. AWS CLI configured, for example:

```bash
aws configure
aws sts get-caller-identity
```

Do not place AWS access keys in Terraform files.

## Deployment

```bash
cp terraform.tfvars.example terraform.tfvars
terraform init
terraform fmt -check
terraform validate
terraform plan -out=tfplan
terraform apply tfplan
```

## Connect through Session Manager

After deployment, use an output command:

```bash
terraform output -json session_manager_commands
```

Or connect directly:

```bash
aws ssm start-session --region us-east-1 --target i-xxxxxxxxxxxxxxxxx
```

No inbound TCP 22 or TCP 3389 rule is created.

## Verify Systems Manager registration

```bash
aws ssm describe-instance-information \
  --region us-east-1 \
  --query 'InstanceInformationList[*].[InstanceId,PingStatus,PlatformName]' \
  --output table
```

## Patch schedules

The defaults are:

- Scan: Saturday at 02:00 UTC
- Install: Sunday at 03:00 UTC
- Approved security and bug-fix updates are delayed by seven days
- Reboot: `RebootIfNeeded`

Change these values in `terraform.tfvars` before deployment.

## NAT Gateway explanation

The Systems Manager endpoints carry management traffic privately. The NAT Gateway lets instances in private subnets initiate outbound connections to Amazon Linux and third-party package repositories to download patches. It does not allow unsolicited inbound internet connections to the instances.

For this lab, both private subnets use one NAT Gateway in AZ1 to reduce cost. A production architecture should normally use one NAT Gateway per Availability Zone or an approved centralized egress design.

## Costs

This package creates billable resources, especially:

- NAT Gateway hourly and data-processing charges
- Three interface VPC endpoints across two subnets
- Five EC2 instances and EBS volumes
- CloudWatch Logs ingestion and storage

Run `terraform destroy` after the lab when resources are no longer needed.

## Destroy

```bash
terraform destroy
```

## Security notes

- EC2 instances receive no public IPv4 addresses.
- The EC2 security group has no inbound rules.
- Session Manager is the administrative access method.
- The package uses the latest Amazon Linux 2023 AMI returned by AWS at deployment time.
- The S3 Gateway Endpoint is associated only with the private route tables.
- Production environments should separate development, test, and production patch waves and add centralized alerting, backups, and change approvals.
