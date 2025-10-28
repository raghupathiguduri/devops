output "vpc_id" {
  value = aws_vpc.main.id
}

output "public_subnet_ids" {
  description = "List of public subnet IDs"
  value       = aws_subnet.public[*].id
}

output "private_subnet_ids" {
  description = "List of private subnet IDs"
  value       = aws_subnet.private[*].id
}

output "default_security_group_id" {
  description = "Default security group ID"
  value       = aws_vpc.main.default_security_group_id
}

output "private_subnets" {
  description = "List of private subnet IDs (alias)"
  value       = aws_subnet.private[*].id
}

output "public_subnets" {
  description = "List of public subnet IDs (alias)"
  value       = aws_subnet.public[*].id
}
