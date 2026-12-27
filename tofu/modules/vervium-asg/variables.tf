variable "name" {
  description = "Name used for the ASG and related resources."
  type        = string
}

variable "ami" {
  description = "AMI ID used by the launch template."
  type        = string
}

variable "instance_type" {
  description = "EC2 instance type."
  type        = string
}

variable "min_instances" {
  description = "Minimum and initial desired instance count."
  type        = number
}

variable "max_instances" {
  description = "Maximum instance count."
  type        = number
}

variable "vpc_id" {
  description = "VPC ID for the instance security group."
  type        = string
}

variable "subnet_ids" {
  description = "Subnet IDs for the Auto Scaling group."
  type        = list(string)
}

variable "target_group_arn" {
  description = "ARN of the ALB target group."
  type        = string
}

variable "key_name" {
  description = "Existing EC2 SSH key pair name."
  type        = string
}

variable "alb_security_group_id" {
  description = "Security group ID of the Application Load Balancer"
  type        = string
}
