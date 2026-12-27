resource "aws_route53_health_check" "endpoint" {
  ip_address        = var.ip
  fqdn              = var.host
  port              = var.port
  type              = upper(var.scheme)
  resource_path     = var.path
  failure_threshold = 3
  request_interval  = 30

  tags = {
    Name = var.name
  }

  lifecycle {
    precondition {
      condition     = try(trimspace(var.ip), "") != "" || try(trimspace(var.host), "") != ""
      error_message = "At least one of ip or host must be provided."
    }
  }
}

# Route 53 HealthCheckStatus metrics are published in us-east-1.
resource "aws_sns_topic" "alerts" {
  provider = aws.us_east_1
  name     = "${var.name}-availability-alerts"
}

resource "aws_sns_topic_subscription" "email" {
  provider  = aws.us_east_1
  for_each  = var.alerts_email_addresses
  topic_arn = aws_sns_topic.alerts.arn
  protocol  = "email"
  endpoint  = each.value
}

resource "aws_cloudwatch_metric_alarm" "unhealthy" {
  provider            = aws.us_east_1
  alarm_name          = "${var.name}-health-check-failed"
  alarm_description   = "Route 53 health check failed for ${var.name}"
  namespace           = "AWS/Route53"
  metric_name         = "HealthCheckStatus"
  dimensions          = { HealthCheckId = aws_route53_health_check.endpoint.id }
  statistic           = "Minimum"
  period              = 60
  evaluation_periods  = 3
  comparison_operator = "LessThanThreshold"
  threshold           = 1
  treat_missing_data  = "missing"
  alarm_actions       = [aws_sns_topic.alerts.arn]
}
