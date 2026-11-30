# Provision Route Table(s) 
This module creates Route Table(s) in AWS

## Environments
This terraform module developed using terraform version 1.16.4 and AWS provider version 6.70.0

## Module Information
Multiple route tables can be created using this module. One route table is created per key in the route_tables map, one route is created per entry in its routes map and the route table is associated with every subnet in its subnet_ids list. This module is written as part of Landingzone implementation and migration activity


## Usage

```hcl

module "dev_route_table" {
  source      = "./welldyne-route-table"
  prov_region = "home_region"
  vpc_id      = module.dev_vpc.vpc_id[0]
  prov_tags   = {
        environment = "dev"
        name        = "welldyne-rt-dev-1"
      }
  route_tables = {
    "welldyne-rt-dev-public" = {
      subnet_ids = [
        module.dev_subnet.subnet_id[0],
        module.dev_subnet.subnet_id[1]
      ]
      routes = {
        "default" = {
          destination_cidr_block = "0.0.0.0/0"
          gateway_id             = module.dev_igw.igw_id[0]
        }
      }
    },
    "welldyne-rt-dev-private" = {
      subnet_ids = [
        module.dev_subnet.subnet_id[2],
        module.dev_subnet.subnet_id[3]
      ]
      routes = {
        "default" = {
          destination_cidr_block = "0.0.0.0/0"
          nat_gateway_id         = module.dev_natgw.natgw_id[0]
        },
        "to-onprem" = {
          destination_cidr_block = "192.168.0.0/16"
          transit_gateway_id     = module.dev_tgw.tgw_id
        }
      }
    }
  }

  providers = {
    aws = aws.home
  }
}


```

## Inputs

### Argument : prov_region (string - home/dr) - provided region
This is the region where the route table(s) to be provisioned (home or dr)

### Argument : vpc_id (string)
The ID of the VPC the route table(s) belong to

### Argument : route_tables (map of object)
Map of route tables to be created. The key of the map is used as the Name tag of the route table. Each entry contains subnet_ids and routes

### Argument : subnet_ids (list of string)
List of subnet IDs to be associated with the route table

### Argument : routes (map of object)
Map of routes to be added to the route table. The key is any label of your choice. Each route contains destination_cidr_block and one of the optional target arguments below

### Argument : destination_cidr_block (string)
The destination CIDR block of the route

### Argument : gateway_id (string - optional)
ID of the internet gateway to be used as the route target

### Argument : nat_gateway_id (string - optional)
ID of the NAT gateway to be used as the route target

### Argument : transit_gateway_id (string - optional)
ID of the transit gateway to be used as the route target

### Argument : vpc_endpoint_id (string - optional)
ID of the VPC endpoint to be used as the route target

### Argument : wd_region (map of string)
Map of home and DR regions. Defaults to home_region = us-east-1 and dr_region = us-west-2

### Argument : prov_tags (map) - provided tags
To add custom tags. The calling script must pass default tags. The default tags contain the madatory tags like mapid, costcenter etc,.

``` hcl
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

### Attribute : route_table_ids
Displays the map of route table name to route table ID of all the route table(s) created.

### Attribute : route_table_arns
Displays the map of route table name to route table ARN of all the route table(s) created.

## How to execute pipeline to create Route Table(s)

Create a terrform file "tc7_route_tables.tf" or use the existing file "tc7_main.tf/tc7_route_tables.tf". Append the below terraform code snippet. replace "< name of my choice >" with the resource creation name you wish. Set the pipeline parameter as below and execute the pipeline

```hcl


module "< name of my choice >" {
  source      = "./welldyne-route-table"
  prov_region = "home_region"
  vpc_id      = module.dev_vpc.vpc_id[0]
  prov_tags   = {
        environment = "dev"
        name        = "welldyne-rt-dev-1"
      }
  route_tables = {
    "welldyne-rt-dev-public" = {
      subnet_ids = [
        module.dev_subnet.subnet_id[0],
        module.dev_subnet.subnet_id[1]
      ]
      routes = {
        "default" = {
          destination_cidr_block = "0.0.0.0/0"
          gateway_id             = module.dev_igw.igw_id[0]
        }
      }
    },
    "welldyne-rt-dev-private" = {
      subnet_ids = [
        module.dev_subnet.subnet_id[2],
        module.dev_subnet.subnet_id[3]
      ]
      routes = {
        "default" = {
          destination_cidr_block = "0.0.0.0/0"
          nat_gateway_id         = module.dev_natgw.natgw_id[0]
        },
        "to-onprem" = {
          destination_cidr_block = "192.168.0.0/16"
          transit_gateway_id     = module.dev_tgw.tgw_id
        }
      }
    }
  }

  providers = {
    aws = aws.home
  }
}


Pipeline Parameter 
Target Name : module.< name of my choice >

```