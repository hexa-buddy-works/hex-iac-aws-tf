# Provision S3 Bucket
This module creates an Amazon S3 Bucket in AWS.

## Environments
This terraform module developed using terraform version 1.16.4 and AWS provider version 6.70.0

## Module Information
This module creates an Amazon S3 Bucket with support for:

Bucket ACL
Bucket Versioning
Bucket Policy
Lifecycle Rules
Bucket Logging
CORS Configuration
Object Lock Configuration
Ownership Controls

The file sample.txt helps to form the data to create an S3 Bucket. This module is written as part of Landingzone implementation and migration activity.


## Usage

```hcl
module "dev_s3" {
  source = "./welldyne-s3"

  bucket        = "welldyne-dev-bucket"
  acl           = "private"
  force_destroy = false

  versioning = true

  tags = {
    environment = "dev"
    application = "welldyne"
  }

  lifecycle_rules = [
    {
      id      = "archive-rule"
      enabled = true
      prefix  = ""
      tags    = {}

      transitions = [
        {
          days          = 30
          storage_class = "STANDARD_IA"
        }
      ]

      expiration = {
        days = 365
      }
    }
  ]

  providers = {
    aws = aws.home
  }
}
```

## Inputs

### Argument : bucket (string)

The name of the S3 Bucket.

### Argument : acl (string) - optional

Canned ACL to apply to the S3 Bucket.

Default Value: private

### Argument : force_destroy (bool) - optional

A boolean that indicates all objects should be deleted from the bucket so that the bucket can be destroyed without error.

Default Value: false

### Argument : bucket_prefix (string) - optional

Creates a unique bucket name beginning with the specified prefix.

Default Value:null

### Argument : object_lock_enabled (bool) - optional

Indicates whether this bucket has an Object Lock configuration enabled.

Default Value: false

### Argument : tags (list) - provided tags

To add custom tags. The calling script must pass default tags. The default tags contain the mandatory tags like mapid, costcenter etc,.

### Argument : lifecycle_rules (list) - optional

List of lifecycle rules to be applied on the bucket.

Supported attributes: 

id                  - Lifecycle Rule Name

enabled             - Enable or Disable Rule

prefix              - Object Prefix Filter

tags                - Object Tag Filter

transitions         - Storage Class Transition Configuration

expiration          - Object Expiry Configuration

### Argument : transitions (list)

Supported attributes: 
days - Number of Days ,
storage_class - Storage Class

Example:
STANDARD_IA
GLACIER
DEEP_ARCHIVE

### Argument : expiration (object)

Supported attributes:days - Number of Days after which objects expire
 
### Argument : logging (object) - optional

Bucket Access Logging Configuration.

Supported attributes:

target_bucket - Bucket where logs are stored

target_prefix - Prefix for log files

### Argument : cors_rules (list) - optional

List of CORS rules to be applied on the bucket.

Supported attributes:

allowed_headers

allowed_methods

allowed_origins

expose_headers

max_age_seconds

### Argument : policy (string) - optional

JSON Policy document to be attached to the bucket.

### Argument : versioning (bool) - optional

Enable or Disable Bucket Versioning.

Default Value: false

File : tc1_versions.tf in the root folder

``` hcl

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

### Attribute : bucket_id

Displays the ID of the S3 Bucket created.

### Attribute : bucket_arn

Displays the ARN of the S3 Bucket created.

### Attribute : bucket_domain_name

Displays the Domain Name of the S3 Bucket created.

### Attribute : bucket_regional_domain_name

Displays the Regional Domain Name of the S3 Bucket created.

### Attribute : hosted_zone_id

Displays the Hosted Zone ID associated with the S3 Bucket.


>[!NOTE]

Versioning configuration is optional and can be enabled using:

versioning = true

>[!NOTE]

Lifecycle rules can be used to automatically transition objects between storage classes or delete them after a specified period.

>[!NOTE]

Bucket logging requires the target bucket to exist before deployment.

>[!CAUTION]

S3 Bucket names must be globally unique across AWS.

Example: welldyne-dev-bucket

may already exist in another AWS account.

>[!CAUTION]

Setting: force_destroy = true

deletes all objects inside the bucket during resource destruction.

## How to execute pipeline to create S3 Bucket
Create a terraform file "tc7_s3.tf" or use the existing file "tc7_main.tf/tc7_s3.tf". Append the below terraform code snippet. Replace "< name of my choice >" with the resource creation name you wish.

Set the pipeline parameter as below and execute the pipeline.

```hcl
module "< name of my choice >" {
  source = "./welldyne-s3"

  bucket = "welldyne-dev-bucket"

  versioning = true

  tags = {
    environment = "dev"
    application = "welldyne"
  }

  providers = {
    aws = aws.home
  }
}

Pipeline Parameter
Target Name : module.< name of my choice >