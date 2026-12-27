output "arn_sns" {
  value = aws_sns_topic.topic.arn
}

output "name_dashboard" {
  value = aws_cloudwatch_dashboard.main.dashboard_name
}
