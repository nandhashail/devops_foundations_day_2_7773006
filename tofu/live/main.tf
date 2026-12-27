terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

# Main AWS provider - Frankfurt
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

# Find the Default VPC
data "aws_vpc" "default" {
  default = true
}

# Find subnets belonging to the Default VPC
data "aws_subnets" "default" {
  filter {
    name   = "vpc-id"
    values = [data.aws_vpc.default.id]
  }
}

# Application Load Balancer
module "vervium_alb" {
  source = "../modules/vervium-alb"

  name       = "vervium-cloud-ai"
  vpc_id     = data.aws_vpc.default.id
  subnet_ids = data.aws_subnets.default.ids
}

# Auto Scaling Group
module "vervium_asg" {
  source = "../modules/vervium-asg"

  name = "vervium-cloud-ai"

  ami           = "ami-06d497f35e2979a9e"
  instance_type = "t3.micro"

  min_instances = 2
  max_instances = 5

  key_name = "nandhashail_keypair"

  vpc_id     = data.aws_vpc.default.id
  subnet_ids = data.aws_subnets.default.ids

  target_group_arn = module.vervium_alb.target_group_arn

  alb_security_group_id = module.vervium_alb.security_group_id
}

# Availability monitoring through the ALB
module "availability_monitoring" {
  source = "../modules/availability-monitoring"

  providers = {
    aws           = aws
    aws.us_east_1 = aws.us_east_1
  }

  name = "vervium-cloud-ai"

  ip     = null
  host   = module.vervium_alb.domain_name
  port   = 80
  path   = "/"
  scheme = "http"

  alerts_email_addresses = [
    "nandhashail@gmail.com"
  ]
}

# ALB DNS name
output "domain_name" {
  description = "DNS name of the Vervium Cloud AI ALB"
  value       = module.vervium_alb.domain_name
}

# Availability monitoring outputs
output "health_check_id" {
  value = module.availability_monitoring.health_check_id
}

output "monitoring_alarm_arn" {
  value = module.availability_monitoring.alarm_arn
}

output "monitoring_sns_topic_arn" {
  value = module.availability_monitoring.sns_topic_arn
}