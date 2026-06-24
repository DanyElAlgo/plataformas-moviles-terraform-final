output "vpc_id" {
  value = aws_vpc.this.id
}

output "public_subnet_ids" {
  value = aws_subnet.public[*].id
}

output "private_subnet_ids" {
  value = aws_subnet.private[*].id
}

output "web_security_group_id" {
  description = "SG for the EC2 web tier (80/443 from internet)."
  value       = aws_security_group.web.id
}

output "rds_security_group_id" {
  value = aws_security_group.rds.id
}
