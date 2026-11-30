# Provision 
This module creates Gateway Load Balancer Endpoint(s) (GWLBE)  in AWS

## Environments
This terraform module developed using terraform version 1.16.4 and AWS provider version 6.70.0

## Module Information
Multiple Gateway Load Balancer Endpoints (GWLBE) can be created using this module. One GWLB endpoint is created per entry in the gwlbes list. Each GWLB endpoint lives in a single subnet / Availability Zone and attaches to one GWLB endpoint service, selected by gwlb_index from the list exported by the welldyne-gwlb module. This module is written as part of Landingzone implementation and migration activity


## Usage

```hcl

module "dev_gwlbe" {
  source      = "./welldyne-gwlbe"
  prov_region = "home_region"
  vpc_id      = module.dev_vpc.vpc_id[0]
  gwlbe_count = 2
  prov_tags   = {
        environment = "dev"
        name        = "welldyne-gwlbe-dev-1"
      }
  gwlb_endpoint_service_name = module.dev_gwlb.gwlb_endpoint_service_name
  gwlbes = [
    {
      name       = "welldyne-gwlbe-dev-az1"
      gwlb_index = 0
      subnet_id  = module.dev_subnet.subnet_id[0]
    },
    {
      name       = "welldyne-gwlbe-dev-az2"
      gwlb_index = 0
      subnet_id  = module.dev_subnet.subnet_id[1]
    }
  ]

  providers = {
    aws = aws.home
  }
}


```

## Inputs

### Argument : gwlbe_count (number)
Number of GWLB endpoints to be created. Value must be a positive integer and must match the number of entries in gwlbes

### Argument : prov_region (string - home/dr) - provided region
This is the region where the GWLB endpoint(s) to be provisioned (home or dr)

### Argument : vpc_id (string)
The ID of the VPC in which the GWLB endpoint(s) to be created. Value is taken from the output of the welldyne-vpc module

### Argument : gwlb_endpoint_service_name (list of string)
The list of GWLB endpoint service names exported by the welldyne-gwlb module. The list must contain at least one non-empty service name

### Argument : name (string)
Name of the GWLB endpoint. Must be non-empty and unique across the list. The endpoint is tagged as "name-gwlbe"

### Argument : gwlb_index (number)
Index of the GWLB endpoint service in gwlb_endpoint_service_name to which the endpoint attaches. Must be a non-negative integer and within the range of the list

### Argument : subnet_id (string)
The ID of the subnet in which the GWLB endpoint to be created. Must be non-empty and unique across the list. One endpoint must be provided per subnet and Availability Zone

### Argument : prov_tags (list) - provided tags
To add custom tags. The calling script must pass default tags. The default tags contain the madatory tags like mapid, costcenter etc,.

```hcl

File : tc1_versions.tf in the root folder

provider "aws" {
  alias  = "home"
  region = var.wd_region["home_region"]

  default_tags {
    tags = local.tags
  }
}

File : tc1_versions.tf

locals {
  tags = {
    cost_center = "cost_center"
    project     = "project_name"
    change_id   = "change_id"
    mapid       = "abc-123"
    owner       = "platform-team"
  }
  dr_tags = {
    cost_center = "cost_center"
    project     = "project_name"
    change_id   = "change_id"
    mapid       = "abc-123"
    owner       = "platform-team"
  }
}

```

## Outputs

### Attribute : 

### Attribute : gwlbe_id
Displays the IDs of all the GWLB endpoint(s) created in the same order as gwlbes.

### Attribute : gwlbe_map
Displays the map of GWLB endpoint name to endpoint ID of all the GWLB endpoint(s) created.

### Attribute : gwlbe_details
Displays the name, ID, ARN, subnet ID and service name of all the GWLB endpoint(s) created in the same order as gwlbes.

## How to execute pipeline to create  

Create a terrform file "tc7_gwlbe.tf" or use the existing file "tc7_main.tf/tc7_gwlbe.tf". Append the below terraform code snippet. replace "< name of my choice >" with the resource creation name you wish. Set the pipeline parameter as below and execute the pipeline

```hcl
 
module "< name of my choice >" {
  source      = "./welldyne-gwlbe"
  prov_region = "home_region"
  vpc_id      = module.dev_vpc.vpc_id[0]
  gwlbe_count = 2
  prov_tags   = {
        environment = "dev"
        name        = "welldyne-gwlbe-dev-1"
      }
  gwlb_endpoint_service_name = module.dev_gwlb.gwlb_endpoint_service_name
  gwlbes = [
    {
      name       = "welldyne-gwlbe-dev-az1"
      gwlb_index = 0
      subnet_id  = module.dev_subnet.subnet_id[0]
    },
    {
      name       = "welldyne-gwlbe-dev-az2"
      gwlb_index = 0
      subnet_id  = module.dev_subnet.subnet_id[1]
    }
  ]

  providers = {
    aws = aws.home
  }
}

Pipeline Parameter 
Target Name : module.< name of my choice >

```