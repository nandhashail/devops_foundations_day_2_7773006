terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = "eu-central-1"
}

variable "ami_id" {
  description = "Vervium CloudAI AMI ID in eu-central-1"
  type        = string
}

variable "key_name" {
  description = "Existing EC2 key pair name in eu-central-1"
  type        = string
}

resource "aws_security_group" "vervium" {
  name_prefix = "vervium-cloud-ai-"
  description = "Vervium CloudAI access"
}

resource "aws_security_group_rule" "http_8080" {
  type              = "ingress"
  from_port         = 8080
  to_port           = 8080
  protocol          = "tcp"
  cidr_blocks       = ["0.0.0.0/0"]
  security_group_id = aws_security_group.vervium.id
}

resource "aws_security_group_rule" "ssh" {
  type              = "ingress"
  from_port         = 22
  to_port           = 22
  protocol          = "tcp"
  cidr_blocks       = ["0.0.0.0/0"]
  security_group_id = aws_security_group.vervium.id
}

resource "aws_security_group_rule" "egress" {
  type              = "egress"
  from_port         = 0
  to_port           = 0
  protocol          = "-1"
  cidr_blocks       = ["0.0.0.0/0"]
  security_group_id = aws_security_group.vervium.id
}

resource "aws_instance" "vervium" {
  ami                         = var.ami_id
  instance_type               = "t3.micro"
  key_name                    = var.key_name
  vpc_security_group_ids      = [aws_security_group.vervium.id]
  associate_public_ip_address = true

  tags = {
    Name = "vervium-cloud-ai"
  }
}

output "ip" {
  value = aws_instance.vervium.public_ip
}
