# Provision Elastic IP(s)
This module creates Elastic IP(s) in AWS.

## Environments
This terraform module developed using terraform version 1.16.4 and AWS provider version 6.70.0

## Module Information
Multiple Elastic IP(s) can be created using this module. The module uses a map-based input structure, allowing users to provision one or more Elastic IPs in a single module invocation. This module is written as part of Landingzone implementation and migration activity.

## Usage

```hcl

module "dev_eip" {
  source      = "./welldyne-eip"
  prov_region = "home_region"

  eips = {
    nat_eip_1 = {
      domain = "vpc"
      tags = {
        environment = "dev"
        purpose     = "nat"
      }
    }

    nat_eip_2 = {
      domain = "vpc"
      tags = {
        environment = "dev"
        purpose     = "nat"
      }
    }

    gwlb_eip = {
      domain = "vpc"
      tags = {
        environment = "dev"
        purpose     = "gwlb"
      }
    }
  }

  prov_tags = {
    application = "welldyne"
  }

  providers = {
    aws = aws.home
  }
}
```

## Inputs
### Argument : prov_region (string - home/dr) - provided region

This is the region where the Elastic IP(s) to be provisioned (home or dr)

### Argument : prov_tags (list) - provided tags

To add custom tags. The calling script must pass default tags. The default tags contain the mandatory tags like mapid, costcenter etc,.

### Argument : eips (map)

Map of Elastic IPs to be created.

Example:

```hcl

eips = {
  nat_eip_1 = {
    domain = "vpc"
    tags = {
      environment = "dev"
      purpose     = "nat"
    }
  }
}

```

### Argument : domain (string) - optional

Specifies the domain where the Elastic IP will be allocated.

### Argument : tags (map) - optional

Tags to be assigned to the Elastic IP.

## Outputs

### Attribute : eip_details

Displays all the Elastic IP details created.

Output includes:id, public_ip, allocation_id, arn

### Attribute : allocation_ids

Displays the Allocation IDs of all Elastic IP(s) created.

### Attribute : public_ips

Displays the Public IP Addresses of all Elastic IP(s) created.

## How to execute pipeline to create  

Create a terraform file "tc7_eips.tf" or use the existing file "tc7_main.tf/tc7_eips.tf". Append the below terraform code snippet. Replace "< name of my choice >" with the resource creation name you wish.

Set the pipeline parameter as below and execute the pipeline.

```hcl

module "< name of my choice >" {
  source      = "./welldyne-eip"
  prov_region = "home_region"

  eips = {
    nat_eip_1 = {
      domain = "vpc"
      tags = {
        environment = "dev"
        purpose     = "nat"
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