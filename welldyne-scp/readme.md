# Provision Service Control Policy (SCP)
This module creates and attaches an AWS Service Control Policy (SCP) to an AWS Organizational Unit (OU).

## Environments
This terraform module developed using terraform version 1.16.4 and AWS provider version 6.70.0

## Module Information
This module creates an AWS Service Control Policy (SCP) and attaches it to an AWS Organizational Unit (OU) within AWS Organizations.

The file sample.txt helps to form the data to create a Service Control Policy. This module is written as part of Landingzone implementation and migration activity.


## Usage

```hcl

module "scp_apply" {
  source          = "./welldyne-scp"

  scp_name        = "DenyAllExceptBilling"

  scp_description = "Deny all actions except billing and budgets"

  scp_policy = <<EOF
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Effect": "Deny",
      "NotAction": [
        "aws-portal:*",
        "budgets:*"
      ],
      "Resource": "*"
    }
  ]
}
EOF

  target_ou_id = "ou-xxxx-xxxxxxxx"

  tags = {
    name = "welldyne-scp-denyall-except-billing-budgets"
  }

  providers = {
    aws = aws.home
  }
}

```

## Inputs

### Argument : scp_name (string)

Name for the Service Control Policy.

### Argument : scp_description (string)

Description for the Service Control Policy.

### Argument : scp_policy (string)

Service Control Policy JSON document.

Example:
```hcl
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Effect": "Deny",
      "NotAction": [
        "aws-portal:*",
        "budgets:*"
      ],
      "Resource": "*"
    }
  ]
}

```
### Argument : target_ou_id (string)

AWS Organizational Unit (OU) ID where the Service Control Policy will be attached.

Example: ou-xxxx-xxxxxxxx

### Argument : tags (list) - provided tags

To add custom tags. The calling script must pass default tags. The default tags contain the mandatory tags like mapid, costcenter etc,.

Example:
```hcl
tags = {
name = "welldyne-scp"
}
```

File : tc1_versions.tf in the root folder
```hcl
provider "aws" {
alias = "home"
region = var.wd_region["home_region"]
 
default_tags {
tags = local.tags
}
}
```
File : tc1_versions.tf
```hcl
locals {
tags = {
cost_center = "cost_center"
project = "project_name"
change_id = "change_id"
mapid = "abc-123"
owner = "platform-team"
}
 
dr_tags = {
cost_center = "cost_center"
project = "project_name"
change_id = "change_id"
mapid = "abc-123"
owner = "platform-team"
}
}
```
## Outputs

### Attribute : scp_policy_id

Displays the ID of the Service Control Policy created.

### Attribute : scp_policy_arn

Displays the ARN of the Service Control Policy created.

>[!NOTE]

This module creates the Service Control Policy and automatically attaches it to the specified Organizational Unit.

>[!NOTE]

The AWS Account executing this module must have permissions to:

organizations:CreatePolicy

organizations:AttachPolicy

organizations:DescribeOrganization

>[!CAUTION]

The target Organizational Unit must already exist before executing this module.

Example: ou-xxxx-xxxxxxxx
 
>[!CAUTION]

A restrictive SCP can inadvertently block access to AWS services for all accounts within the target Organizational Unit. Validate the policy carefully before applying it.

## How to execute pipeline to create SCP

Create a terraform file "tc7_scp.tf" or use the existing file "tc7_main.tf/tc7_scp.tf". Append the below terraform code snippet. Replace "< name of my choice >" with the resource creation name you wish.

Set the pipeline parameter as below and execute the pipeline.

```hcl

module "< name of my choice >" {
  source = "./welldyne-scp"

  scp_name        = "DenyAllExceptBilling"

  scp_description = "Deny all actions except billing and budgets"

  scp_policy = <<EOF
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Effect": "Deny",
      "NotAction": [
        "aws-portal:*",
        "budgets:*"
      ],
      "Resource": "*"
    }
  ]
}
EOF

  target_ou_id = "ou-xxxx-xxxxxxxx"

  tags = {
    name = "welldyne-scp-policy"
  }

  providers = {
    aws = aws.home
  }
}


Pipeline Parameter 
Target Name : module.< name of my choice >

```