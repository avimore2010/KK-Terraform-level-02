resource "aws_sns_topic" "sns_topic" {
  name = "devops-sns-topic"
}
# EC2 Instance
resource "aws_instance" "devops_ec2" {
  ami           = "ami-0c02fb55956c7d316"
  instance_type = "t2.micro"

  tags = {
    Name = "devops-ec2"
  }
}

# CloudWatch Alarm
resource "aws_cloudwatch_metric_alarm" "devops_alarm" {
  alarm_name          = "devops-alarm"
  comparison_operator = "GreaterThanOrEqualToThreshold"
  evaluation_periods  = 1
  metric_name         = "CPUUtilization"
  namespace           = "AWS/EC2"
  period              = 300
  statistic           = "Average"
  threshold           = 90
  alarm_description   = "Triggers if CPU utilization >= 90% for 5 minutes"
  alarm_actions       = [aws_sns_topic.sns_topic.arn]

  dimensions = {
    InstanceId = aws_instance.devops_ec2.id
  }
}

#outputs.tf

output "KKE_instance_name" {
  value = aws_instance.devops_ec2.tags["Name"]
}

output "KKE_alarm_name" {
  value = aws_cloudwatch_metric_alarm.devops_alarm.alarm_name
}
