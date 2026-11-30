# Provision Gateway Load Balancer(s)
This module creates Gateway Load Balancer(s) (GWLB) in AWS.

## Environments
This terraform module developed using terraform version 1.16.4 and AWS provider version 6.70.0

## Module Information
Multiple Gateway Load Balancer(s) can be created using this module. The file sample.txt helps to form the data to create Gateway Load Balancer(s). This module is written as part of Landing zone implementation and migration activity.

The file sample.txt demonstrates the format required to provision multiple Gateway Load Balancers and Target Groups. The value of gwlb_count should match the number of items specified in the gwlbs list.


## Usage

```hcl
module "dev_gwlb" {
  source      = "./welldyne-gwlb"
  prov_region = "home_region"
  vpc_id      = module.dev_vpc.vpc_id[0]

  gwlb_count = 1

  gwlbs = [
    {
      name = "welldyne-gwlb-dev"

      subnet_mappings = [
        {
          subnet_id = module.dev_subnet.subnet_id[0]
        },
        {
          subnet_id = module.dev_subnet.subnet_id[1]
        }
      ]
    }
  ]

  gwlb_target_groups = [
    {
      name              = "welldyne-gwlb-dev-tg"
      target_type       = "instance"
      health_check_port = 80
    }
  ]

  prov_tags = {
    environment = "dev"
    name        = "welldyne-gwlb-dev"
  }

  providers = {
    aws = aws.home
  }
}
```

## Inputs

### Argument : gwlb_count (number)

Number of Gateway Load Balancer(s) to be created.

> [!CAUTION]

The argument gwlb_count and the number of objects in the gwlbs list must be the same.

Example:

``` hcl 
gwlb_count = 2

gwlbs = [
  {...},
  {...}
]

```

### Argument : prov_region (string - home/dr) - provided region

This is the region where the Gateway Load Balancer(s) to be provisioned (home or dr)

### Argument : vpc_id (string)

The VPC ID where the Gateway Load Balancer Target Group(s) will be created.

### Argument : prov_tags (list) - provided tags

To add custom tags. The calling script must pass default tags. The default tags contain the mandatory tags like mapid, costcenter etc,.

### Argument : gwlbs (list)

List of Gateway Load Balancers to be created.

Example:

``` hcl
gwlbs = [
  {
    name = "welldyne-gwlb-dev"

    subnet_mappings = [
      {
        subnet_id = "subnet-xxxxxxxx"
      },
      {
        subnet_id = "subnet-yyyyyyyy"
      }
    ]
  }
]
```

### Argument : name (string)

Name of the Gateway Load Balancer.

### Argument : subnet_mappings (list)

Subnet mappings associated with the Gateway Load Balancer.

Supported attributes: subnet_id-> Subnet ID where the GWLB will be attached

Example:
```hcl

subnet_mappings = [
{
subnet_id = "subnet-xxxxxxxx"
},
{
subnet_id = "subnet-yyyyyyyy"
}
]
```
### Argument : gwlb_enable_cross_zone_load_balancing (bool) - optional

Whether the Gateway Load Balancer spreads traffic across appliances in all Availability Zones.

Default Value: false

### Argument : enable_deletion_protection (bool) - optional

Whether deletion protection is enabled on the Gateway Load Balancer.

Default Value: false

### Argument : gwlb_health_check_port (number) - optional

Port used by the Gateway Load Balancer to perform health checks on the appliances.

Default Value: 80

### Argument : gwlb_service_acceptance_required (bool) - optional

Whether Endpoint Service connection requests require manual acceptance.

Default Value: false

### Argument : gwlb_target_groups (list)

List of Gateway Load Balancer Target Groups to be created.

Example:
```hcl
gwlb_target_groups = [
{
name = "welldyne-gwlb-dev-tg"
target_type = "instance"
health_check_port = 80
}
]

```
### Argument : target_type (string)

Specifies the target type for the Gateway Load Balancer Target Group.

Supported values:instance , ip

### Argument : health_check_port (number)

Port used by the Gateway Load Balancer to perform health checks on the appliance targets.

>[!CAUTION]

The argument gwlb_count and the number of objects in the gwlb_target_groups list must be the same.

The module associates Gateway Load Balancers and Target Groups using the same list index.

Example:

gwlbs[0] -> gwlb_target_groups[0]
gwlbs[1] -> gwlb_target_groups[1]

>[!NOTE]

The output gwlb_endpoint_service_name can be consumed directly by the welldyne-gwlbe module to create Gateway Load Balancer Endpoints (GWLBE).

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

### Attribute : Attribute : gwlb_arn

Displays the ARNs of all the Gateway Load Balancer(s) created.

### Attribute : gwlb_target_group_arn

Displays the ARNs of all the Gateway Load Balancer Target Group(s) created.

### Attribute : gwlb_endpoint_service_name

Displays the Endpoint Service Name(s) created for the Gateway Load Balancer(s).

These Endpoint Service Names can be consumed by the GWLBE module to create Gateway Load Balancer Endpoints.

## How to execute pipeline to create  

Create a terraform file "tc7_gwlbs.tf" or use the existing file "tc7_main.tf/tc7_gwlbs.tf". Append the below terraform code snippet. Replace "< name of my choice >" with the resource creation name you wish.

Set the pipeline parameter as below and execute the pipeline.

```hcl
module "< name of my choice >" {
  source      = "./welldyne-gwlb"
  prov_region = "home_region"
  vpc_id      = module.dev_vpc.vpc_id[0]

  gwlb_count = 1

  gwlbs = [
    {
      name = "welldyne-gwlb-dev"

      subnet_mappings = [
        {
          subnet_id = module.dev_subnet.subnet_id[0]
        },
        {
          subnet_id = module.dev_subnet.subnet_id[1]
        }
      ]
    }
  ]

  gwlb_target_groups = [
    {
      name              = "welldyne-gwlb-dev-tg"
      target_type       = "instance"
      health_check_port = 80
    }
  ]

  prov_tags = {
    environment = "dev"
    name        = "welldyne-gwlb-dev"
  }

  providers = {
    aws = aws.home
  }
}


Pipeline Parameter 
Target Name : module.< name of my choice >

```