output "instance_id" {
  description = "Instance id, also the SSM target."
  value       = aws_instance.this.id
}

output "public_ports" {
  description = "Ports open to the internet."
  value       = toset(keys(aws_vpc_security_group_ingress_rule.public))
}
