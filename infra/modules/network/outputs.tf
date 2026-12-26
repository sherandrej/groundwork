output "vpc_id" {
  description = "VPC id."
  value       = aws_vpc.this.id
}

output "public_subnet_ids" {
  description = "Public subnet ids by availability zone."
  value       = { for az, subnet in aws_subnet.public : az => subnet.id }
}
