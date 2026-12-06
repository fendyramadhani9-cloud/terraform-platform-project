output "instance_id" {
  description = "ID of the provisioned EC2 instance."
  value       = aws_instance.app.id
}

output "private_ip" {
  description = "Private IP address of the EC2 instance."
  value       = aws_instance.app.private_ip
}

output "public_ip" {
  description = "Public IP address of the EC2 instance."
  value       = aws_instance.app.public_ip
}

output "instance_state" {
  description = "Current state of the EC2 instance."
  value       = aws_instance.app.instance_state
}
