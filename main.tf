terraform {
  required_version = ">= 1.10.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }

  backend "s3" {
    bucket                      = "terraform-platform-state"
    key                         = "platform/terraform.tfstate"
    region                      = "us-east-1"
    use_lockfile                = true
    use_path_style              = true
    skip_credentials_validation = true
    skip_requesting_account_id  = true
    skip_metadata_api_check     = true
    skip_region_validation      = true

    endpoints = {
      s3 = "https://127.0.0.1:9297"
    }
  }
}

provider "aws" {
  region                      = var.aws_region
  skip_credentials_validation = true
  skip_requesting_account_id  = true
  skip_metadata_api_check     = true
  s3_use_path_style           = true

  endpoints {
    ec2 = var.emulator_endpoint
    s3  = var.emulator_endpoint
    sts = var.emulator_endpoint
    iam = var.emulator_endpoint
  }
}

locals {
  name_prefix = "${var.project_name}-${var.environment}"
  common_tags = {
    Project     = var.project_name
    Environment = var.environment
    ManagedBy   = "Terraform"
  }
}

module "network" {
  source = "./modules/network"

  name_prefix        = local.name_prefix
  vpc_cidr           = var.vpc_cidr
  public_subnet_cidr = var.public_subnet_cidr
  availability_zone  = var.availability_zone
  allowed_cidr       = var.allowed_cidr
  ingress_ports      = var.ingress_ports
  tags               = local.common_tags
}

module "compute" {
  source = "./modules/compute"

  name_prefix         = local.name_prefix
  ami_id              = var.ami_id
  instance_type       = var.instance_type
  subnet_id           = module.network.public_subnet_id
  security_group_ids  = [module.network.security_group_id]
  associate_public_ip = true
  tags                = local.common_tags
}

module "storage" {
  source = "./modules/storage"

  bucket_name        = "${local.name_prefix}-artifacts"
  force_destroy      = true
  versioning_enabled = var.bucket_versioning_enabled
  tags               = local.common_tags
}
