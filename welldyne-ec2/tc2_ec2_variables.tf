variable "ec2_instances" {
  description = "EC2 configurations."

  type = list(object({
    name                        = string
    ami_id                      = string
    instance_type               = string
    subnet_id                   = string
    private_ip                  = optional(string)
    associate_public_ip_address = optional(bool, false)
    vpc_security_group_ids      = list(string)
    key_name                    = optional(string)
  }))

  validation {
    condition     = length(var.ec2_instances) > 0
    error_message = "At least one EC2 instance is required."
  }

  validation {
    condition = alltrue([
      for instance in var.ec2_instances :
      can(regex("^ami-[0-9a-f]{8,17}$", instance.ami_id))
    ])
    error_message = "Invalid AMI ID."
  }

  validation {
    condition = alltrue([
      for instance in var.ec2_instances :
      can(regex("^[a-z][0-9a-z]*\\.[a-z0-9]+$", instance.instance_type
      ))
    ])
    error_message = "Invalid instance type."
  }

  validation {
    condition = alltrue([
      for instance in var.ec2_instances : length(instance.vpc_security_group_ids) > 0
    ])
    error_message = "Security Group is required."
  }

  validation {
    condition = (length(var.ec2_instances) == length(distinct([
      for instance in var.ec2_instances : instance.name
      ]))
    )

    error_message = "EC2 instance names must be unique."
  }

  validation {
    condition = alltrue([
      for instance in var.ec2_instances :
      (
        instance.private_ip == null ?
        true :
        can(cidrhost("${instance.private_ip}/32", 0))
      )
    ])
    error_message = "Invalid private IP address."
  }

  validation {
    condition = alltrue([
      for instance in var.ec2_instances :
      length(trimspace(instance.name)) > 0
    ])
    error_message = "Instance name cannot be empty."
  }
}

variable "user_data" {
  description = "User data script passed to the EC2 instances."
  type        = string
  default     = null
}

variable "ipv6_address_count" {
  description = "Number of IPv6 addresses assigned to the primary network interface."
  type        = number
  default     = 0

  validation {
    condition     = var.ipv6_address_count >= 0
    error_message = "ipv6_address_count must be zero or greater."
  }
}

variable "ipv6_addresses" {
  description = "Specific IPv6 addresses assigned to the primary network interface."
  type        = list(string)
  default     = []
}

variable "monitoring" {
  description = "Whether detailed monitoring is enabled."
  type        = bool
  default     = false
}

variable "tenancy" {
  description = "Instance tenancy."
  type        = string
  default     = "default"

  validation {
    condition = contains(
      ["default", "dedicated", "host"],
    var.tenancy)
    error_message = "tenancy must be default, dedicated, or host."
  }
}

variable "ebs_optimized" {
  description = "Whether the instance is EBS optimized."
  type        = bool
  default     = true
}

variable "disable_api_termination" {
  description = "Whether termination protection is enabled."
  type        = bool
  default     = false
}

variable "instance_initiated_shutdown_behavior" {
  description = "Behavior when the instance shuts down."
  type        = string
  default     = "stop"

  validation {
    condition = contains(
      ["stop", "terminate"],
    var.instance_initiated_shutdown_behavior)
    error_message = "instance_initiated_shutdown_behavior must be stop or terminate."
  }
}

variable "source_dest_check" {
  description = "Whether source and destination checking is enabled."
  type        = bool
  default     = true
}

variable "hibernation" {
  description = "Whether hibernation is enabled."
  type        = bool
  default     = false
}

variable "get_password_data" {
  description = "Whether password data is retrieved from the instance."
  type        = bool
  default     = false
}

variable "cpu_core_count" {
  description = "Number of CPU cores."
  type        = number
  default     = null
}

variable "cpu_threads_per_core" {
  description = "Number of threads per CPU core."
  type        = number
  default     = null
}

variable "cpu_credits" {
  description = "CPU credit option for burstable instances."
  type        = string
  default     = "standard"

  validation {
    condition = contains(
      ["standard", "unlimited"],
    var.cpu_credits)
    error_message = "cpu_credits must be standard or unlimited."
  }
}

variable "capacity_reservation_preference" {
  description = "Capacity reservation preference."
  type        = string
  default     = "open"

  validation {
    condition = contains(
      ["open", "none"],
    var.capacity_reservation_preference)
    error_message = "capacity_reservation_preference must be open or none."
  }
}

variable "enclave_enabled" {
  description = "Whether Nitro Enclaves are enabled."
  type        = bool
  default     = false
}

variable "auto_recovery" {
  description = "Automatic recovery behavior."
  type        = string
  default     = "default"

  validation {
    condition = contains(
      ["default", "disabled"],
    var.auto_recovery)
    error_message = "auto_recovery must be default or disabled."
  }
}

variable "http_endpoint" {
  description = "Whether the instance metadata endpoint is enabled."
  type        = string
  default     = "enabled"

  validation {
    condition = contains(
      ["enabled", "disabled"],
    var.http_endpoint)
    error_message = "http_endpoint must be enabled or disabled."
  }
}

variable "http_tokens" {
  description = "Whether IMDSv2 tokens are required."
  type        = string
  default     = "required"

  validation {
    condition = contains(
      ["optional", "required"],
    var.http_tokens)
    error_message = "http_tokens must be optional or required."
  }
}

variable "http_put_response_hop_limit" {
  description = "Metadata service response hop limit."
  type        = number
  default     = 1

  validation {
    condition     = var.http_put_response_hop_limit >= 1 && var.http_put_response_hop_limit <= 64
    error_message = "http_put_response_hop_limit must be between 1 and 64."
  }
}

variable "instance_metadata_tags" {
  description = "Whether instance tags are available through instance metadata."
  type        = string
  default     = "disabled"

  validation {
    condition = contains(["enabled", "disabled"],
    var.instance_metadata_tags)
    error_message = "instance_metadata_tags must be enabled or disabled."
  }
}

variable "placement_group" {
  description = "Placement group name."
  type        = string
  default     = null
}

variable "host_id" {
  description = "Dedicated host ID."
  type        = string
  default     = null
}

variable "root_volume_type" {
  description = "Root EBS volume type."
  type        = string
  default     = "gp3"

  validation {
    condition = contains(
      ["gp2", "gp3", "io1", "io2", "st1", "sc1", "standard"],
      var.root_volume_type
    )
    error_message = "Invalid root EBS volume type."
  }
}

variable "root_volume_size" {
  description = "Root EBS volume size in GiB."
  type        = number
  default     = 50

  validation {
    condition     = var.root_volume_size > 0
    error_message = "root_volume_size must be greater than zero."
  }
}

variable "root_iops" {
  description = "Root EBS volume IOPS."
  type        = number
  default     = null

  validation {
    condition = (
      contains(
        ["gp3", "io1", "io2"],
        var.root_volume_type
      ) ||
      var.root_iops == null
    )

    error_message = "IOPS supported only with GP3, IO1, or IO2."
  }
}

variable "root_throughput" {
  description = "Root EBS volume throughput in MiB/s."
  type        = number
  default     = null

  validation {

    condition = (
      var.root_volume_type == "gp3" ||
      var.root_throughput == null
    )

    error_message = "Throughput is supported only with GP3 volumes."
  }
}

variable "root_delete_on_termination" {
  description = "Whether the root volume is deleted on termination."
  type        = bool
  default     = true
}

variable "root_encrypted" {
  description = "Whether the root volume is encrypted."
  type        = bool
  default     = true
}

variable "root_kms_key_id" {
  description = "KMS key ID for root volume encryption."
  type        = string
  default     = null
}

variable "root_tags" {
  description = "Tags applied to the root EBS volume."
  type        = map(string)
  default     = {}
}

variable "ebs_block_devices" {
  description = "Additional EBS volumes attached to every EC2 instance."

  type = list(object({
    device_name           = string
    volume_type           = string
    volume_size           = number
    iops                  = optional(number)
    throughput            = optional(number)
    delete_on_termination = optional(bool, true)
    encrypted             = optional(bool, true)
    kms_key_id            = optional(string)
    snapshot_id           = optional(string)
    tags                  = optional(map(string), {})
  }))

  default = []

  validation {
    condition = alltrue([
      for device in var.ebs_block_devices :
      contains(
        ["gp2", "gp3", "io1", "io2", "st1", "sc1", "standard"],
        device.volume_type
      )
    ])
    error_message = "Invalid EBS block device volume type."
  }
}

variable "tags" {
  description = "Common tags applied to EC2 instances."
  type        = map(string)
  default     = {}
}