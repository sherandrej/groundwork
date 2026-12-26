terraform {
  required_version = ">= 1.10"

  # Bucket, key and region come from backend.hcl; S3 holds the lock as well.
  backend "s3" {
    use_lockfile = true
    encrypt      = true
  }

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }
}

provider "aws" {
  region = var.region
  default_tags {
    tags = { Project = "groundwork", Environment = "demo", ManagedBy = "opentofu" }
  }
}

module "network" {
  source = "../../modules/network"

  name = "groundwork-demo"
  cidr = "10.20.0.0/16"
  azs  = ["${var.region}a", "${var.region}b"]
}

module "host" {
  source = "../../modules/host"

  name             = "groundwork-demo"
  vpc_id           = module.network.vpc_id
  subnet_id        = module.network.public_subnet_ids["${var.region}a"]
  key_name         = var.key_name
  public_tcp_ports = var.public_tcp_ports
}
