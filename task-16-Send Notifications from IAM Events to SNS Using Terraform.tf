# Create SNS Topic
resource "aws_sns_topic" "nautilus_sns_topic" {
  name = local.KKE_SNS_TOPIC_NAME
}

# Create IAM Role for EC2 instances
resource "aws_iam_role" "nautilus_sns_role" {
  name = local.KKE_ROLE_NAME

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
          Service = "ec2.amazonaws.com"
        }
      }
    ]
  })
}

# Create managed IAM policy for SNS publish permissions
resource "aws_iam_policy" "nautilus_sns_policy" {
  name        = local.KKE_POLICY_NAME
  description = "Policy to allow publishing messages to SNS topic"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "sns:Publish"
        ]
        Resource = aws_sns_topic.nautilus_sns_topic.arn
      }
    ]
  })
}

# Attach the managed policy to the role
resource "aws_iam_role_policy_attachment" "nautilus_sns_policy_attachment" {
  role       = aws_iam_role.nautilus_sns_role.name
  policy_arn = aws_iam_policy.nautilus_sns_policy.arn
}

# Create instance profile for EC2 instances to use the role
resource "aws_iam_instance_profile" "nautilus_sns_instance_profile" {
  name = "${local.KKE_ROLE_NAME}-instance-profile"
  role = aws_iam_role.nautilus_sns_role.name
}

#locals.tf
locals {
  KKE_SNS_TOPIC_NAME = "nautilus-sns-topic"
  KKE_ROLE_NAME      = "nautilus-sns-role"
  KKE_POLICY_NAME    = "nautilus-sns-policy"
}

#outputs.tf

output "kke_sns_topic_name" {
  description = "The name of the SNS topic"
  value       = aws_sns_topic.nautilus_sns_topic.name
}

output "kke_role_name" {
  description = "The name of the IAM role"
  value       = aws_iam_role.nautilus_sns_role.name
}

output "kke_policy_name" {
  description = "The name of the IAM policy"
  value       = aws_iam_policy.nautilus_sns_policy.name
}