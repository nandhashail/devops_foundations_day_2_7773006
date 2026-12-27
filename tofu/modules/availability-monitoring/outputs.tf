output "health_check_id" {
  value = aws_route53_health_check.endpoint.id
}

output "alarm_arn" {
  value = aws_cloudwatch_metric_alarm.unhealthy.arn
}

output "sns_topic_arn" {
  value = aws_sns_topic.alerts.arn
}
