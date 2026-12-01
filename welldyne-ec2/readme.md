# Provision 
This module creates EC2 instance(s) in AWS

## Environments
This terraform module developed using terraform version 1.16.4 and AWS provider version 6.70.0


## Module Information
Multiple EC2 instances can be created using this module. One EC2 instance is created per entry in the ec2_instances list. Instance specific values such as name, AMI, instance type, subnet, IP addresses, security groups and key pair are taken from each entry, while the remaining settings such as availability zone, CPU, metadata, root volume, additional EBS volumes and network interfaces are common to all instances. This module is written as part of Landingzone implementation and migration activity.

## Usage

```hcl

module "dev_ec2" {
  source    = "./welldyne-ec2"
  ec2_count = 2
  tags      = {
        environment = "dev"
        name        = "welldyne-ec2-dev-1"
      }
  ec2_instances = [
    {
      name                        = "welldyne-ec2-dev-app-1"
      ami_id                      = "ami-0abcdef1234567890"
      instance_type               = "t3.medium"
      subnet_id                   = module.dev_subnet.subnet_id[0]
      private_ip                  = "10.0.1.10"
      associate_public_ip_address = false
      vpc_security_group_ids      = [module.dev_sg.sg_id[0]]
      key_name                    = "welldyne-dev-key"
    },
    {
      name                        = "welldyne-ec2-dev-app-2"
      ami_id                      = "ami-0abcdef1234567890"
      instance_type               = "t3.medium"
      subnet_id                   = module.dev_subnet.subnet_id[1]
      private_ip                  = "10.0.2.10"
      associate_public_ip_address = false
      vpc_security_group_ids      = [module.dev_sg.sg_id[0]]
      key_name                    = "welldyne-dev-key"
    }
  ]

  availability_zone                    = "us-east-1a"
  user_data                            = null
  ipv6_address_count                   = 0
  ipv6_addresses                       = []
  monitoring                           = true
  tenancy                              = "default"
  ebs_optimized                        = true
  disable_api_termination              = false
  instance_initiated_shutdown_behavior = "stop"
  source_dest_check                    = true
  hibernation                          = false
  get_password_data                    = false

  cpu_core_count                  = 1
  cpu_threads_per_core            = 2
  cpu_credits                     = "standard"
  capacity_reservation_preference = "open"
  enclave_enabled                 = false
  auto_recovery                   = "default"

  http_endpoint               = "enabled"
  http_tokens                 = "required"
  http_put_response_hop_limit = 1
  instance_metadata_tags      = "disabled"

  placement_group = null
  host_id         = null

  root_volume_type           = "gp3"
  root_volume_size           = 50
  root_iops                  = 3000
  root_throughput            = 125
  root_delete_on_termination = true
  root_encrypted             = true
  root_kms_key_id            = null
  root_tags                  = { Name = "welldyne-ec2-dev-root" }

  ebs_block_devices = [
    {
      device_name           = "/dev/sdf"
      volume_type           = "gp3"
      volume_size           = 100
      iops                  = 3000
      throughput            = 125
      delete_on_termination = true
      encrypted             = true
      kms_key_id            = null
      snapshot_id           = null
      tags                  = { Name = "welldyne-ec2-dev-data" }
    }
  ]

  network_interfaces = []

  providers = {
    aws = aws.home
  }
}


```

## Inputs

### Argument : ec2_count (number)
Number of EC2 instances to be created. Default is 1

### Argument : ec2_instances (list of object)
List of EC2 instances to be created. Each entry contains name, ami_id, instance_type, subnet_id, private_ip, associate_public_ip_address, vpc_security_group_ids and key_name

### Argument : name (string)
Name of the EC2 instance. Used as the Name tag of the instance

### Argument : ami_id (string)
The AMI ID to be used to launch the instance

### Argument : instance_type (string)
The instance type of the EC2 instance

### Argument : subnet_id (string)
The ID of the subnet in which the instance to be launched

### Argument : private_ip (string - optional)
The private IP address to be assigned to the instance

### Argument : associate_public_ip_address (bool - optional)
Whether to associate a public IP address with the instance. Default is false

### Argument : vpc_security_group_ids (list of string)
List of security group IDs to be attached to the instance

### Argument : key_name (string - optional)
Name of the key pair to be used for the instance

### Argument : availability_zone (string)
The availability zone in which the instance(s) to be launched

### Argument : user_data (string)
User data to be provided when launching the instance(s)

### Argument : ipv6_address_count (number)
Number of IPv6 addresses to be associated with the primary network interface

### Argument : ipv6_addresses (list of string)
List of IPv6 addresses to be associated with the primary network interface

### Argument : monitoring (bool)
Whether detailed monitoring to be enabled for the instance(s)

### Argument : tenancy (string - default/dedicated/host)
Tenancy of the instance(s)

### Argument : ebs_optimized (bool)
Whether the instance(s) to be EBS optimized

### Argument : disable_api_termination (bool)
Whether termination protection to be enabled for the instance(s)

### Argument : instance_initiated_shutdown_behavior (string - stop/terminate)
Shutdown behavior of the instance(s)

### Argument : source_dest_check (bool)
Whether source/destination check to be enabled for the instance(s)

### Argument : hibernation (bool)
Whether hibernation to be enabled for the instance(s)

### Argument : get_password_data (bool)
Whether to wait and retrieve the password data of the instance(s)

### Argument : cpu_core_count (number)
Number of CPU cores for the instance(s)

### Argument : cpu_threads_per_core (number)
Number of threads per CPU core for the instance(s)

### Argument : cpu_credits (string - standard/unlimited)
Credit option for CPU usage of the instance(s)

### Argument : capacity_reservation_preference (string - open/none)
Capacity reservation preference of the instance(s)

### Argument : enclave_enabled (bool)
Whether Nitro Enclaves to be enabled for the instance(s)

### Argument : auto_recovery (string - default/disabled)
Automatic recovery behavior of the instance(s)

### Argument : http_endpoint (string - enabled/disabled)
Whether the instance metadata service endpoint to be enabled

### Argument : http_tokens (string - optional/required)
Whether the instance metadata service requires session tokens (IMDSv2)

### Argument : http_put_response_hop_limit (number)
Desired HTTP PUT response hop limit for instance metadata requests

### Argument : instance_metadata_tags (string - enabled/disabled)
Whether access to instance tags from the instance metadata service to be enabled

### Argument : placement_group (string)
Name of the placement group in which the instance(s) to be launched

### Argument : host_id (string)
ID of the dedicated host on which the instance(s) to be launched

### Argument : root_volume_type (string)
Volume type of the root block device

### Argument : root_volume_size (number)
Size of the root block device in GiB

### Argument : root_iops (number)
IOPS of the root block device

### Argument : root_throughput (number)
Throughput of the root block device in MiB/s

### Argument : root_delete_on_termination (bool)
Whether the root block device to be deleted on instance termination

### Argument : root_encrypted (bool)
Whether the root block device to be encrypted

### Argument : root_kms_key_id (string)
KMS key ID to be used to encrypt the root block device

### Argument : root_tags (map)
Tags to be assigned to the root block device

### Argument : ebs_block_devices (list of object)
List of additional EBS volumes to be attached to the instance(s). Each entry contains device_name, volume_type, volume_size, iops, throughput, delete_on_termination, encrypted, kms_key_id, snapshot_id and tags

### Argument : network_interfaces (list of object)
List of network interfaces to be attached to the instance(s). Each entry contains device_index and network_interface_id

### Argument : tags (map) - provided tags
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

### Attribute : instance_ids
Displays the IDs of all the EC2 instance(s) created.

### Attribute : private_ips
Displays the private IP addresses of all the EC2 instance(s) created.

### Attribute : public_ips
Displays the public IP addresses of all the EC2 instance(s) created.

### Attribute : instance_arns
Displays the ARNs of all the EC2 instance(s) created.

## How to execute pipeline to create  

Create a terrform file "tc7_ec2.tf" or use the existing file "tc7_main.tf/tc7_ec2.tf". Append the below terraform code snippet. replace "< name of my choice >" with the resource creation name you wish. Set the pipeline parameter as below and execute the pipeline

```hcl


module "< name of my choice >" {
  source    = "./welldyne-ec2"
  ec2_count = 2
  tags      = {
        environment = "dev"
        name        = "welldyne-ec2-dev-1"
      }
  ec2_instances = [
    {
      name                        = "welldyne-ec2-dev-app-1"
      ami_id                      = "ami-0abcdef1234567890"
      instance_type               = "t3.medium"
      subnet_id                   = module.dev_subnet.subnet_id[0]
      private_ip                  = "10.0.1.10"
      associate_public_ip_address = false
      vpc_security_group_ids      = [module.dev_sg.sg_id[0]]
      key_name                    = "welldyne-dev-key"
    },
    {
      name                        = "welldyne-ec2-dev-app-2"
      ami_id                      = "ami-0abcdef1234567890"
      instance_type               = "t3.medium"
      subnet_id                   = module.dev_subnet.subnet_id[1]
      private_ip                  = "10.0.2.10"
      associate_public_ip_address = false
      vpc_security_group_ids      = [module.dev_sg.sg_id[0]]
      key_name                    = "welldyne-dev-key"
    }
  ]

  availability_zone                    = "us-east-1a"
  user_data                            = null
  ipv6_address_count                   = 0
  ipv6_addresses                       = []
  monitoring                           = true
  tenancy                              = "default"
  ebs_optimized                        = true
  disable_api_termination              = false
  instance_initiated_shutdown_behavior = "stop"
  source_dest_check                    = true
  hibernation                          = false
  get_password_data                    = false

  cpu_core_count                  = 1
  cpu_threads_per_core            = 2
  cpu_credits                     = "standard"
  capacity_reservation_preference = "open"
  enclave_enabled                 = false
  auto_recovery                   = "default"

  http_endpoint               = "enabled"
  http_tokens                 = "required"
  http_put_response_hop_limit = 1
  instance_metadata_tags      = "disabled"

  placement_group = null
  host_id         = null

  root_volume_type           = "gp3"
  root_volume_size           = 50
  root_iops                  = 3000
  root_throughput            = 125
  root_delete_on_termination = true
  root_encrypted             = true
  root_kms_key_id            = null
  root_tags                  = { Name = "welldyne-ec2-dev-root" }

  ebs_block_devices = [
    {
      device_name           = "/dev/sdf"
      volume_type           = "gp3"
      volume_size           = 100
      iops                  = 3000
      throughput            = 125
      delete_on_termination = true
      encrypted             = true
      kms_key_id            = null
      snapshot_id           = null
      tags                  = { Name = "welldyne-ec2-dev-data" }
    }
  ]

  network_interfaces = []

  providers = {
    aws = aws.home
  }
}

Pipeline Parameter 
Target Name : module.< name of my choice >

```