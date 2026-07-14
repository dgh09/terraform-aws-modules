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

locals {
  tags = {
    Environment = "example"
    Project     = "terraform-aws-modules"
    ManagedBy   = "terraform"
  }
}

module "vpc" {
  source = "../../modules/vpc"

  name               = "fargate-example"
  cidr_block         = "10.10.0.0/16"
  availability_zones = ["${var.region}a", "${var.region}b"]

  enable_nat_gateway = true
  single_nat_gateway = true

  tags = local.tags
}

module "app" {
  source = "../../modules/ecs-fargate"

  name               = "fargate-example"
  vpc_id             = module.vpc.vpc_id
  public_subnet_ids  = module.vpc.public_subnet_ids
  private_subnet_ids = module.vpc.private_subnet_ids

  container_image = "public.ecr.aws/nginx/nginx:1.27"
  container_port  = 80
  cpu             = 256
  memory          = 512
  desired_count   = 2

  tags = local.tags
}
