output "iam_role_name" {
  description = "IAM role name attached to EC2 instances."
  value       = aws_iam_role.app.name
}

output "asg_name" {
  description = "Auto Scaling group name."
  value       = aws_autoscaling_group.app.name
}

output "security_group_id" {
  description = "Security group ID used by the launch template."
  value       = aws_security_group.app.id
}
