data "aws_region" "current" {}


resource "aws_sns_topic" "topic" {
  name              = "${var.project}-${var.environment}-sns"
  kms_master_key_id = var.arn_kms
}

resource "aws_sns_topic_subscription" "email" {
  topic_arn = aws_sns_topic.topic.arn
  protocol  = "email"
  endpoint  = var.email
}

resource "aws_cloudwatch_metric_alarm" "ecs" {
  alarm_name          = "${var.project}-${var.environment}-ecs"
  comparison_operator = "GreaterThanOrEqualToThreshold"
  evaluation_periods  = 2
  metric_name         = "CPUUtilization"
  namespace           = "AWS/ECS"
  period              = 300
  statistic           = "Average"
  threshold           = 70
  alarm_description   = "This metric monitors ecs cpu utilization"
  alarm_actions       = [aws_sns_topic.topic.arn]
  dimensions = {
    ClusterName = var.cluster_name,
    ServiceName = var.service_name
  }
}

resource "aws_cloudwatch_metric_alarm" "alb" {
  alarm_name          = "${var.project}-${var.environment}-alb"
  comparison_operator = "GreaterThanOrEqualToThreshold"
  evaluation_periods  = 2
  metric_name         = "HTTPCode_Target_5XX_Count"
  namespace           = "AWS/ApplicationELB"
  period              = 300
  statistic           = "Sum"
  threshold           = 5
  alarm_description   = "This metric monitors alb http code"
  alarm_actions       = [aws_sns_topic.topic.arn]
  treat_missing_data  = "notBreaching"
  dimensions          = { LoadBalancer = var.alb_arn_suffix }
}

resource "aws_cloudwatch_dashboard" "main" {
  dashboard_name = "${var.project}-${var.environment}-dashboard"

  dashboard_body = jsonencode({
    widgets = [
      {
        type   = "metric"
        x      = 0
        y      = 0
        width  = 12
        height = 6
        properties = {
          title   = "ECS Service - CPU Utilization (%)"
          view    = "timeSeries"
          region  = data.aws_region.current.region
          stacked = false
          period  = 60
          stat    = "Average"
          metrics = [
            [
              "AWS/ECS",
              "CPUUtilization",
              "ClusterName", var.cluster_name,
              "ServiceName", var.service_name
            ]
          ]
          yAxis = {
            left = {
              min = 0
              max = 100
            }
          }
        }
      },

      {
        type   = "metric"
        x      = 12
        y      = 0
        width  = 12
        height = 6
        properties = {
          title   = "ALB - Requests vs Target 5XX Errors"
          view    = "timeSeries"
          region  = data.aws_region.current.region
          stacked = false
          period  = 60
          stat    = "Sum"
          metrics = [
            [
              "AWS/ApplicationELB",
              "RequestCount",
              "LoadBalancer", var.alb_arn_suffix,
              { label = "Total Requests", color = "#1f77b4" }
            ],
            [
              "AWS/ApplicationELB",
              "HTTPCode_Target_5XX_Count",
              "LoadBalancer", var.alb_arn_suffix,
              { label = "Target 5XX Errors", color = "#d62728", yAxis = "right" }
            ]
          ]
        }
      }
    ]
  })
}
