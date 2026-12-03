variable "wd_region" {
  type = map(string)
  default = {
    home_region = "us-east-1"
    dr_region   = "us-west-2"
  }
  description = "Map of home and DR regions."
}

variable "prov_region" {
  type        = string
  default     = "home_region"
  description = "Provisioning region (selector)."
  validation {
    condition     = contains(["home_region", "dr_region"], var.prov_region)
    error_message = "prov_region must be home_region or dr_region."
  }
}

variable "vpc_id" {
  description = "ID of the VPC the route table belongs to."
  type        = string
}

variable "prov_tags" {
  description = "A map of tags to assign to the route table."
  type        = map(string)
}

variable "route_tables" {
  description = "Map of route tables"
  type = map(object({
    subnet_ids = list(string)
    routes = map(object({
      destination_cidr_block = string
      gateway_id = optional(string)
      nat_gateway_id = optional(string)
      transit_gateway_id = optional(string)
      vpc_endpoint_id = optional(string)
    }))
  }))
}

locals {
  route_entries = merge([
    for rt_name, rt in var.route_tables :
    {
      for route_name, route in rt.routes :
      "${rt_name}-${route_name}" => {
        route_table_name = rt_name
        destination_cidr_block = route.destination_cidr_block
        gateway_id = try(route.gateway_id, null)
        nat_gateway_id = try(route.nat_gateway_id, null)
        transit_gateway_id = try(route.transit_gateway_id, null)
        vpc_endpoint_id = try(route.vpc_endpoint_id, null)
      }
    }
  ]...)
}

locals {
  subnet_associations = merge([
    for rt_name, rt in var.route_tables :
    {
      for idx, subnet_id in rt.subnet_ids :
      "${rt_name}-${idx}" => {
        route_table_name = rt_name
        subnet_id        = subnet_id
      }
    }
  ]...)
}