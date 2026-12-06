variable "name_prefix" {
  description = "Prefix applied to compute resource names."
  type        = string
}

variable "ami_id" {
  description = "AMI ID used to launch the EC2 instance on the AWS Emulator."
  type        = string
}

variable "instance_type" {
  description = "EC2 instance type."
  type        = string
  default     = "t3.micro"
}

variable "subnet_id" {
  description = "Subnet ID where the instance is placed."
  type        = string
}

variable "security_group_ids" {
  description = "List of security group IDs attached to the instance."
  type        = list(string)
}

variable "associate_public_ip" {
  description = "Whether to assign a public IP address to the instance."
  type        = bool
  default     = true
}

variable "tags" {
  description = "Common tags applied to compute resources."
  type        = map(string)
  default     = {}
}
