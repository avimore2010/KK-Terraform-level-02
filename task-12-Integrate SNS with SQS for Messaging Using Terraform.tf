# Configure the AWS Provider
terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = "us-east-1" # Change this to your preferred region
}

# Create SNS topic
resource "aws_sns_topic" "xfusion_sns_topic" {
  name = "xfusion-sns-topic"

  tags = {
    Name        = "xfusion-sns-topic"
    Environment = "DevOps"
    Purpose     = "Messaging System"
  }
}

# Create SQS queue
resource "aws_sqs_queue" "xfusion_sqs_queue" {
  name = "xfusion-sqs-queue"

  tags = {
    Name        = "xfusion-sqs-queue"
    Environment = "DevOps"
    Purpose     = "Messaging System"
  }
}

# Create SQS queue policy to allow SNS to send messages
resource "aws_sqs_queue_policy" "xfusion_sqs_policy" {
  queue_url = aws_sqs_queue.xfusion_sqs_queue.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Principal = {
          Service = "sns.amazonaws.com"
        }
        Action   = "sqs:SendMessage"
        Resource = aws_sqs_queue.xfusion_sqs_queue.arn
        Condition = {
          ArnEquals = {
            "aws:SourceArn" = aws_sns_topic.xfusion_sns_topic.arn
          }
        }
      }
    ]
  })
}

# Subscribe SQS queue to SNS topic
resource "aws_sns_topic_subscription" "xfusion_sns_sqs_subscription" {
  topic_arn = aws_sns_topic.xfusion_sns_topic.arn
  protocol  = "sqs"
  endpoint  = aws_sqs_queue.xfusion_sqs_queue.arn

  depends_on = [aws_sqs_queue_policy.xfusion_sqs_policy]
}


# Output the SNS topic ARN
output "kke_sns_topic_arn" {
  description = "The ARN of the SNS topic"
  value       = aws_sns_topic.xfusion_sns_topic.arn
}

# Output the SQS queue URL
output "kke_sqs_queue_url" {
  description = "The URL of the SQS queue"
  value       = aws_sqs_queue.xfusion_sqs_queue.url
}