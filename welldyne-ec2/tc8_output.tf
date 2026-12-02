output "instance_ids" {
  description = "Instance IDs"
  value = {
    for k, v in aws_instance.wd_ec2 :
    k => v.id
  }
}

output "private_ips" {
  description = "Private IPs"
  value = {
    for k, v in aws_instance.wd_ec2 :
    k => v.private_ip
  }
}

output "public_ips" {
  description = "Public IPs"
  value = {
    for k, v in aws_instance.wd_ec2 :
    k => v.public_ip
  }
}

output "instance_arns" {
  description = "Instance ARNs"
  value = {
    for k, v in aws_instance.wd_ec2 :
    k => v.arn
  }
}

output "instance_map" {
  description = "Instance details"

  value = {
    for name, instance in aws_instance.wd_ec2 :
    name => {
      id              = instance.id
      arn             = instance.arn
      private_ip      = instance.private_ip
      public_ip       = instance.public_ip
      subnet_id       = instance.subnet_id
      security_groups = instance.security_groups

    }
  }
}