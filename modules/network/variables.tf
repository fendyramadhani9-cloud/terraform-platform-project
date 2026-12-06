variable "name_prefix" {
  description = "Prefix applied to network resource names."
  type        = string
}

variable "vpc_cidr" {
  description = "CIDR block for the VPC."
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
  description = "CIDR block permitted for inbound security group rules."
  type        = string
  default     = "10.0.0.0/8"
}

variable "ingress_ports" {
  description = "List of TCP ports to allow inbound."
  type        = list(number)
  default     = [22, 80]
}

variable "tags" {
  description = "Common tags applied to all network resources."
  type        = map(string)
  default     = {}
}
