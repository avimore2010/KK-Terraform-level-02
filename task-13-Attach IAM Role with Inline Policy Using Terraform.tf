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

# Create IAM Role
resource "aws_iam_role" "devops_role" {
  name = var.KKE_ROLE_NAME

  # Trust policy that allows EC2 instances to assume this role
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

  tags = {
    Name        = var.KKE_ROLE_NAME
    Environment = "DevOps"
    Purpose     = "IAM Access Control"
  }
}

# Create IAM Policy for listing EC2 instances
resource "aws_iam_policy" "devops_policy" {
  name        = var.KKE_POLICY_NAME
  description = "Policy that allows listing EC2 instances"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "ec2:DescribeInstances",
          "ec2:DescribeInstanceStatus",
          "ec2:DescribeInstanceAttribute",
          "ec2:DescribeInstanceTypes"
        ]
        Resource = "*"
      }
    ]
  })

  tags = {
    Name        = var.KKE_POLICY_NAME
    Environment = "DevOps"
    Purpose     = "EC2 List Access"
  }
}

# Attach the policy to the role
resource "aws_iam_role_policy_attachment" "devops_policy_attachment" {
  role       = aws_iam_role.devops_role.name
  policy_arn = aws_iam_policy.devops_policy.arn
}

#variables.tf
# Variable for IAM Role name
variable "KKE_ROLE_NAME" {
  description = "Name of the IAM role"
  type        = string
  default     = "devops-role"
}

# Variable for IAM Policy name
variable "KKE_POLICY_NAME" {
  description = "Name of the IAM policy"
  type        = string
  default     = "devops-policy"
}

#terraform.tfvars
# IAM Role and Policy names
#KKE_ROLE_NAME   = "devops-role"
#KKE_POLICY_NAME = "devops-policy"

#outputs.tf
# Output the IAM role name
output "kke_iam_role_name" {
  description = "Name of the created IAM role"
  value       = aws_iam_role.devops_role.name
}

# Output the IAM policy name
output "kke_iam_policy_name" {
  description = "Name of the created IAM policy"
  value       = aws_iam_policy.devops_policy.name
}