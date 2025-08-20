# Create the Kinesis Data Stream
resource "aws_kinesis_stream" "xfusion_kinesis_stream" {
  name        = "xfusion-kinesis-stream"
  shard_count = 1

  # Enable shard-level metrics for enhanced monitoring
  shard_level_metrics = [
    "IncomingRecords",
    "IncomingBytes",
    "OutgoingRecords",
    "OutgoingBytes",
    "WriteProvisionedThroughputExceeded",
    "ReadProvisionedThroughputExceeded",
    "IteratorAgeMilliseconds"
  ]

  # Retention period for data records (24 hours default)
  retention_period = 24

  # Encryption configuration (optional but recommended)
  encryption_type = "KMS"
  kms_key_id      = "alias/aws/kinesis"

  tags = {
    Name        = "xfusion-kinesis-stream"
    Environment = "production"
    Team        = "Nautilus DevOps"
    Purpose     = "Streaming Infrastructure Monitoring"
  }
}

# Create CloudWatch Alarm for Write Provisioned Throughput Exceeded
resource "aws_cloudwatch_metric_alarm" "xfusion_kinesis_alarm" {
  alarm_name          = "xfusion-kinesis-alarm"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = "1"
  metric_name         = "WriteProvisionedThroughputExceeded"
  namespace           = "AWS/Kinesis"
  period              = "60"
  statistic           = "Sum"
  threshold           = "1"
  alarm_description   = "This metric monitors Kinesis write throughput exceeded events"
  alarm_actions       = [aws_sns_topic.kinesis_alerts.arn]
  ok_actions          = [aws_sns_topic.kinesis_alerts.arn]
  treat_missing_data  = "notBreaching"

  dimensions = {
    StreamName = aws_kinesis_stream.xfusion_kinesis_stream.name
  }

  tags = {
    Name        = "xfusion-kinesis-alarm"
    Environment = "production"
    Team        = "Nautilus DevOps"
    Purpose     = "Kinesis Throughput Monitoring"
  }
}

# Create SNS Topic for Kinesis Alerts
resource "aws_sns_topic" "kinesis_alerts" {
  name = "xfusion-kinesis-alerts"

  tags = {
    Name        = "xfusion-kinesis-alerts"
    Environment = "production"
    Team        = "Nautilus DevOps"
    Purpose     = "Kinesis Alert Notifications"
  }
}

# Create SNS Topic Policy
resource "aws_sns_topic_policy" "kinesis_alerts_policy" {
  arn = aws_sns_topic.kinesis_alerts.arn

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Principal = {
          Service = "cloudwatch.amazonaws.com"
        }
        Action = "sns:Publish"
        Resource = aws_sns_topic.kinesis_alerts.arn
        Condition = {
          StringEquals = {
            "aws:SourceAccount" = data.aws_caller_identity.current.account_id
          }
        }
      }
    ]
  })
}

# Get current AWS account ID
data "aws_caller_identity" "current" {}

# Optional: Create additional CloudWatch Alarms for comprehensive monitoring
resource "aws_cloudwatch_metric_alarm" "kinesis_incoming_records" {
  alarm_name          = "xfusion-kinesis-incoming-records-low"
  comparison_operator = "LessThanThreshold"
  evaluation_periods  = "2"
  metric_name         = "IncomingRecords"
  namespace           = "AWS/Kinesis"
  period              = "300"
  statistic           = "Sum"
  threshold           = "1"
  alarm_description   = "This metric monitors low incoming records to Kinesis stream"
  treat_missing_data  = "breaching"

  dimensions = {
    StreamName = aws_kinesis_stream.xfusion_kinesis_stream.name
  }

  tags = {
    Name        = "xfusion-kinesis-incoming-records-low"
    Environment = "production"
    Team        = "Nautilus DevOps"
    Purpose     = "Kinesis Health Monitoring"
  }
}

# Optional: Create CloudWatch Dashboard for Kinesis monitoring
resource "aws_cloudwatch_dashboard" "kinesis_dashboard" {
  dashboard_name = "xfusion-kinesis-monitoring"

  dashboard_body = jsonencode({
    widgets = [
      {
        type   = "metric"
        x      = 0
        y      = 0
        width  = 12
        height = 6

        properties = {
          metrics = [
            ["AWS/Kinesis", "IncomingRecords", "StreamName", aws_kinesis_stream.xfusion_kinesis_stream.name],
            [".", "IncomingBytes", ".", "."],
            [".", "OutgoingRecords", ".", "."],
            [".", "OutgoingBytes", ".", "."]
          ]
          period = 300
          stat   = "Sum"
          region = data.aws_region.current.name
          title  = "Kinesis Stream Metrics"
        }
      },
      {
        type   = "metric"
        x      = 0
        y      = 6
        width  = 12
        height = 6

        properties = {
          metrics = [
            ["AWS/Kinesis", "WriteProvisionedThroughputExceeded", "StreamName", aws_kinesis_stream.xfusion_kinesis_stream.name],
            [".", "ReadProvisionedThroughputExceeded", ".", "."]
          ]
          period = 300
          stat   = "Sum"
          region = data.aws_region.current.name
          title  = "Kinesis Throughput Exceeded Events"
        }
      }
    ]
  })
}

# Get current AWS region
data "aws_region" "current" {}

#outputs.tf
output "kke_kinesis_stream_name" {
  value       = aws_kinesis_stream.xfusion_kinesis_stream.name
  description = "The name of the Kinesis data stream"
}

output "kke_kinesis_alarm_name" {
  value       = aws_cloudwatch_metric_alarm.xfusion_kinesis_alarm.alarm_name
  description = "The name of the CloudWatch alarm"
}