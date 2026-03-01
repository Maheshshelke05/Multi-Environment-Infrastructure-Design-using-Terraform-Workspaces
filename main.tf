locals {
  env = terraform.workspace

  settings = {
    dev = {
      instance_type  = "t3.micro"
      ami            = "ami-0c94855ba95c71c99"
      extra_sg_rules = []
      bucket_suffix  = "dev"
      cidr_block     = "10.0.0.0/16"
      public_subnets = ["10.0.1.0/24"]
    }

    staging = {
      instance_type  = "t3.small"
      ami            = "ami-0c94855ba95c71c99"
      extra_sg_rules = []
      bucket_suffix  = "staging"
      cidr_block     = "10.0.0.0/16"
      public_subnets = ["10.0.2.0/24"]
    }

    production = {
      instance_type = "t3.large"
      ami           = "ami-0c94855ba95c71c99"
      extra_sg_rules = [
        {
          from_port   = 22
          to_port     = 22
          protocol    = "tcp"
          cidr_blocks = ["10.0.0.0/16"]
          description = "SSH from internal network"
        }
      ]
      bucket_suffix  = "prod"
      cidr_block     = "10.0.0.0/16"
      public_subnets = ["10.0.3.0/24", "10.0.4.0/24"]
      azs            = ["us-east-1a", "us-east-1b"]
    }
  }
}

provider "aws" {
  region = var.aws_region
}

module "vpc" {
  source              = "./modules/vpc"
  environment         = local.env
  cidr_block          = local.settings[local.env].cidr_block
  public_subnet_cidrs = local.settings[local.env].public_subnets
  availability_zones  = lookup(local.settings[local.env], "azs", [])
  tags = {
    Project = "multi-env"
  }
}

module "security_group" {
  source      = "./modules/security_group"
  environment = local.env
  vpc_id      = module.vpc.vpc_id
  ingress_rules = concat([
    {
      from_port   = 80
      to_port     = 80
      protocol    = "tcp"
      cidr_blocks = ["0.0.0.0/0"]
      description = "Allow HTTP"
    }
  ], local.settings[local.env].extra_sg_rules)
  tags = {
    Project = "multi-env"
  }
}

module "ec2" {
  source             = "./modules/ec2"
  environment        = local.env
  ami                = local.settings[local.env].ami
  instance_type      = local.settings[local.env].instance_type
  subnet_id          = module.vpc.public_subnet_ids[0]
  security_group_ids = [module.security_group.security_group_id]
  tags = {
    Project = "multi-env"
  }
}

module "s3" {
  source      = "./modules/s3"
  environment = local.env
  bucket_name = "multi-env-app-${local.settings[local.env].bucket_suffix}"
  tags = {
    Project = "multi-env"
  }
}
