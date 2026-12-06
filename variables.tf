variable "project_name" {
  description = "Project identifier used to name and tag resources."
  type        = string
}

variable "environment" {
  description = "Deployment environment name (e.g., dev, staging, prod)."
  type        = string
}

variable "aws_region" {
  description = "AWS region targeted on the AWS Emulator."
  type        = string
  default     = "us-east-1"
}

variable "emulator_endpoint" {
  description = "HTTPS endpoint URL for the local AWS Emulator."
  type        = string
  default     = "https://127.0.0.1:9297"
}

variable "vpc_cidr" {
  description = "CIDR block for the platform VPC."
  type        = string
}

variable "public_subnet_cidr" {
  description = "CIDR block for the public subnet."
  type        = string
}

variable "availability_zone" {
  description = "Availability zone for the public subnet."
  type        = string
}

variable "allowed_cidr" {
  description = "CIDR block permitted for inbound web/admin traffic."
  type        = string
}

variable "ingress_ports" {
  description = "TCP ports allowed inbound to the web security group."
  type        = list(number)
}

variable "ami_id" {
  description = "AMI ID used for the EC2 instance on the AWS Emulator."
  type        = string
}

variable "instance_type" {
  description = "EC2 instance type for the application server."
  type        = string
}

variable "bucket_versioning_enabled" {
  description = "Whether versioning is enabled on the S3 bucket."
  type        = bool
  default     = true
}
