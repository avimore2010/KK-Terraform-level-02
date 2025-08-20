provider "aws" {
  region = "us-east-1"
}

# Create AWS Secrets Manager secret
resource "aws_secretsmanager_secret" "nautilus_secret" {
  name = var.KKE_SECRET_NAME
}

resource "aws_secretsmanager_secret_version" "nautilus_secret_version" {
  secret_id     = aws_secretsmanager_secret.nautilus_secret.id
  secret_string = var.KKE_SECRET_VALUE
}

# Create IAM role for EC2
resource "aws_iam_role" "nautilus_app_role" {
  name = var.KKE_ROLE_NAME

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

# Attach inline policy to allow retrieving the secret
resource "aws_iam_role_policy" "nautilus_app_policy" {
  name = var.KKE_POLICY_NAME
  role = aws_iam_role.nautilus_app_role.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = [
          "secretsmanager:GetSecretValue"
        ]
        Effect   = "Allow"
        Resource = aws_secretsmanager_secret.nautilus_secret.arn
      }
    ]
  })
}

#variables.tf
variable "KKE_SECRET_NAME" {
  description = "Name of the AWS Secrets Manager secret"
  type        = string
  default     = "nautilus-app-secret"
}

variable "KKE_SECRET_VALUE" {
  description = "Secret string value in JSON format"
  type        = string
  default     = "{\"db_user\":\"admin\",\"db_pass\":\"supersecret\"}"
}

variable "KKE_ROLE_NAME" {
  description = "IAM role name for EC2 access"
  type        = string
  default     = "nautilus-app-role"
}

variable "KKE_POLICY_NAME" {
  description = "IAM policy name for retrieving the secret"
  type        = string
  default     = "nautilus-app-policy"
}

#outputs.tf
output "KKE_secret_name" {
  value       = aws_secretsmanager_secret.nautilus_secret.name
  description = "The name of the AWS Secrets Manager secret"
}

output "KKE_role_name" {
  value       = aws_iam_role.nautilus_app_role.name
  description = "The name of the IAM role"
}

output "KKE_policy_name" {
  value       = aws_iam_role_policy.nautilus_app_policy.name
  description = "The name of the IAM policy"
}
