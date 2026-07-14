terraform {
  required_version = ">= 1.6"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = ">= 5.0"
    }
  }
}

provider "aws" {
  region = var.region
}

module "vpc" {
  source = "../../modules/vpc"

  name               = "example"
  cidr_block         = "10.0.0.0/16"
  availability_zones = ["${var.region}a", "${var.region}b"]

  enable_nat_gateway = true
  single_nat_gateway = true

  tags = {
    Environment = "example"
    Project     = "terraform-aws-modules"
    ManagedBy   = "terraform"
  }
}
