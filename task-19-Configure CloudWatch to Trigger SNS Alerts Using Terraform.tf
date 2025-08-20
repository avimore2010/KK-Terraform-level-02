# Add your code below
# --- Section 1: SNS Topic ---
# This resource creates an SNS topic named 'devops-sns-topic'
# Notifications will be published to this topic when the alarm triggers.
resource "aws_sns_topic" "devops_sns_topic" {
  name = "devops-sns-topic"
}

# --- Section 2: Mock EC2 Instance ---
# A dummy EC2 instance is created to have a valid InstanceId for the CloudWatch alarm.
# A real-world scenario would use an existing instance or multiple instances.
resource "aws_instance" "devops_instance" {
  ami           = "ami-0c55b159cbfafe1f0" # Amazon Linux 2 AMI, change if using another region
  instance_type = "t2.micro"
  tags = {
    Name = "devops-monitored-instance"
  }
}

# --- Section 3: CloudWatch Alarm ---
# This resource creates a CloudWatch alarm to monitor the CPUUtilization of the EC2 instance.
resource "aws_cloudwatch_metric_alarm" "devops_cpu_alarm" {
  alarm_name          = "devops-cpu-alarm"
  comparison_operator = "GreaterThanOrEqualToThreshold"
  evaluation_periods  = "1"
  metric_name         = "CPUUtilization"
  namespace           = "AWS/EC2"
  period              = "300"
  statistic           = "Average"
  threshold           = "80"

  # The dimensions block specifies which resource to monitor.
  # Here we monitor the specific EC2 instance created above.
  dimensions = {
    InstanceId = aws_instance.devops_instance.id
  }

  # Enable the alarm action to trigger the SNS topic.
  alarm_actions = [aws_sns_topic.devops_sns_topic.arn]
  actions_enabled = true
}

# --- Section 4: SNS Topic Policy ---
# This policy is required to allow CloudWatch to publish messages to the SNS topic.
# The `source_arn` condition ensures only the alarm can publish to the topic.
resource "aws_sns_topic_policy" "devops_sns_topic_policy" {
  arn    = aws_sns_topic.devops_sns_topic.arn
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect    = "Allow"
        Principal = {
          Service = "cloudwatch.amazonaws.com"
        }
        Action    = "SNS:Publish"
        Resource  = aws_sns_topic.devops_sns_topic.arn
        Condition = {
          ArnEquals = {
            "aws:SourceArn" = aws_cloudwatch_metric_alarm.devops_cpu_alarm.arn
          }
        }
      }
    ]
  })
}

#outputs.tf
output "KKE_sns_topic_name" {
  value = aws_sns_topic.devops_sns_topic.name
  description = "The name of the created SNS topic."
}

# Output the name of the CloudWatch alarm.
output "KKE_cloudwatch_alarm_name" {
  value = aws_cloudwatch_metric_alarm.devops_cpu_alarm.alarm_name
  description = "The name of the created CloudWatch alarm."
}