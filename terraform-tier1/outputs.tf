output "public_ip" {
  description = "Public IP of web instance"
  value       = aws_eip.web_eip.public_ip
}

output "instance_id" {
  value = aws_instance.frontend.id
}