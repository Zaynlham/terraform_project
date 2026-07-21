# Terraform AWS Learning Lab

A small, safe project for learning Terraform fundamentals with AWS. It creates a VPC, public subnet, internet gateway, route table, security group, and Amazon Linux EC2 instance—but **only when you set `create_ec2 = true`**.

## What you will learn

| Concept | Where to see it |
| --- | --- |
| Providers and version constraints | `provider.tf` |
| Input variables and validation | `variables.tf` |
| Resources, data sources, and dependencies | `main.tf` |
| Outputs | `outputs.tf` |
| Local configuration and ignored files | `terraform.tfvars.example`, `.gitignore` |

## Prerequisite: AWS credentials

The AWS provider verifies credentials during `terraform plan`, even when the safety switch is off. Install and configure the AWS CLI first (for example, `aws configure`), or export a short-lived AWS credential set. Use a least-privilege learning account where possible—never put credentials in `.tf` or `.tfvars` files.

## Start safely

1. Confirm Terraform is installed: `terraform version`
2. Format and validate the configuration:

   ```bash
   terraform fmt -recursive
   terraform init
   terraform validate
   ```

3. Copy the example configuration and inspect the safe plan (with your AWS credentials configured):

   ```bash
   cp terraform.tfvars.example terraform.tfvars
   terraform plan
   ```

   With `create_ec2 = false`, the plan should show no AWS resources to add. This is a useful first check that variables, outputs, and state commands work.

## Create the AWS lab

Creating AWS resources can incur charges. Configure AWS credentials using the AWS CLI or environment variables, then edit `terraform.tfvars`:

```hcl
create_ec2      = true
allow_ssh       = true
ssh_ingress_cidr = "YOUR.PUBLIC.IP.ADDRESS/32"
```

Run `terraform plan -out=tfplan`, carefully read it, then apply the reviewed plan:

```bash
terraform apply tfplan
```

Terraform prints the instance public IP as an output. By default, the security group has no inbound rules. If you enable SSH, restrict it to your own `/32` IP as shown above and ensure you have an appropriate key/SSM access strategy before attempting to connect.

## Always clean up

When you finish a lab, remove every resource Terraform created:

```bash
terraform destroy
```

Review the destroy plan before confirming. Leaving an EC2 instance or public IP running may cost money.

## Suggested exercises

1. Change `project_name`, run `terraform plan`, and explain which tags change.
2. Enable `create_ec2`, inspect Terraform's dependency graph with `terraform graph`.
3. Add a `Owner` entry to `local.common_tags`.
4. Change `instance_type` and observe the plan before applying.
5. Run `terraform state list` after an apply, then run `terraform destroy`.

## Important habits

- Run `terraform fmt` and `terraform validate` before every commit.
- Review `terraform plan` before every `apply` or `destroy`.
- Never commit `terraform.tfvars`, state files, or credentials.
- For real teams, use remote state with locking (for AWS, an S3 backend plus a locking mechanism) and separate environments.
