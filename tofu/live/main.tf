terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region  = "eu-central-1"
  profile = "personal-mgmt-admin"
}

# EC2 Instance 1
module "vervium_ec2" {
  source = "git::https://github.com/nandhashail/opentofu-modules.git//vervium-ec2?ref=v1.0.0"

  name          = "vervium-cloud-ai"
  ami           = "ami-097e4b253515ffff0"
  instance_type = "t3.micro"
  key_name      = "nandhashail_keypair"
}

# EC2 Instance 2
module "vervium_ec2_2" {
  source = "git::https://github.com/nandhashail/opentofu-modules.git//vervium-ec2?ref=v1.0.0"

  name          = "vervium-cloud-ai-2"
  ami           = "ami-097e4b253515ffff0"
  instance_type = "t3.micro"
  key_name      = "nandhashail_keypair"
}

# EC2 Instance 3
module "vervium_ec2_3" {
  source = "git::https://github.com/nandhashail/opentofu-modules.git//vervium-ec2?ref=v1.0.0"

  name          = "vervium-cloud-ai-3"
  ami           = "ami-097e4b253515ffff0"
  instance_type = "t3.micro"
  key_name      = "nandhashail_keypair"
}

# Outputs from each module
output "ip" {
  value = module.vervium_ec2.ip
}

output "ip_2" {
  value = module.vervium_ec2_2.ip
}

output "ip_3" {
  value = module.vervium_ec2_3.ip
}