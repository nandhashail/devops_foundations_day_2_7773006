variable "name" {
  description = "Name used for the ALB and target group, and as a prefix for the security group."
  type        = string
}

variable "vpc_id" {
  description = "VPC ID for the target group and ALB security group."
  type        = string
}

variable "subnet_ids" {
  description = "Subnet IDs for the application load balancer (at least two in different Availability Zones)."
  type        = list(string)
}
