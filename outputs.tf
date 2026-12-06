output "vpc_id" {
  description = "ID of the platform VPC."
  value       = module.network.vpc_id
}

output "public_subnet_id" {
  description = "ID of the public subnet."
  value       = module.network.public_subnet_id
}

output "security_group_id" {
  description = "ID of the web security group."
  value       = module.network.security_group_id
}

output "instance_id" {
  description = "ID of the EC2 application instance."
  value       = module.compute.instance_id
}

output "instance_private_ip" {
  description = "Private IP address of the EC2 instance."
  value       = module.compute.private_ip
}

output "instance_public_ip" {
  description = "Public IP address of the EC2 instance."
  value       = module.compute.public_ip
}

output "bucket_id" {
  description = "Name of the S3 artifacts bucket."
  value       = module.storage.bucket_id
}

output "bucket_arn" {
  description = "ARN of the S3 artifacts bucket."
  value       = module.storage.bucket_arn
}
