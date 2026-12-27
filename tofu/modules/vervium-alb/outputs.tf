output "domain_name" {
  description = "DNS name of the application load balancer."
  value       = aws_lb.alb.dns_name
}

output "alb_arn" {
  description = "ARN of the application load balancer."
  value       = aws_lb.alb.arn
}

output "target_group_arn" {
  description = "ARN of the app target group."
  value       = aws_lb_target_group.app.arn
}

output "security_group_id" {
  description = "ID of the ALB security group."
  value       = aws_security_group.alb.id
}
