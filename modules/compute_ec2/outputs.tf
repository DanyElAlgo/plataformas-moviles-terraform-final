output "public_ip" {
  description = "Elastic IP — point your A records (purchases/inventory subdomains) here."
  value       = aws_eip.this.public_ip
}

output "instance_id" {
  value = aws_instance.this.id
}
