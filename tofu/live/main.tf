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

# AWS provider for Route 53 monitoring
provider "aws" {
  alias   = "us_east_1"
  region  = "us-east-1"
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

# Availability Monitoring for EC2 Instance 1
module "availability_monitoring" {
  source = "../modules/availability-monitoring"

  providers = {
    aws           = aws
    aws.us_east_1 = aws.us_east_1
  }

  name = "vervium-cloud-ai"

  ip     = module.vervium_ec2.ip
  host   = null
  port   = 8080
  path   = "/"
  scheme = "http"

  alerts_email_addresses = [
    "nandhashail@gmail.com"
  ]
}

output "health_check_id" {
  value = module.availability_monitoring.health_check_id
}

output "monitoring_alarm_arn" {
  value = module.availability_monitoring.alarm_arn
}

output "monitoring_sns_topic_arn" {
  value = module.availability_monitoring.sns_topic_arn
}
