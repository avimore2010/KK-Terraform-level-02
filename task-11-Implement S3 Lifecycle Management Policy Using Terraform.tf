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

# Create S3 bucket
resource "aws_s3_bucket" "devops_lifecycle_bucket" {
  bucket = "devops-lifecycle-12627"

  tags = {
    Name        = "devops-lifecycle-12627"
    Environment = "DevOps"
    Purpose     = "Lifecycle Management"
  }
}

# Enable S3 bucket versioning
resource "aws_s3_bucket_versioning" "devops_lifecycle_versioning" {
  bucket = aws_s3_bucket.devops_lifecycle_bucket.id
  versioning_configuration {
    status = "Enabled"
  }
}

# Create lifecycle configuration
resource "aws_s3_bucket_lifecycle_configuration" "devops_lifecycle_rule" {
  bucket = aws_s3_bucket.devops_lifecycle_bucket.id

  rule {
    id     = "devops-lifecycle-rule"
    status = "Enabled"

    # Transition to STANDARD_IA after 30 days
    transition {
      days          = 30
      storage_class = "STANDARD_IA"
    }

    # Delete objects after 365 days
    expiration {
      days = 365
    }

    # Apply to all objects in the bucket
    filter {
      prefix = ""
    }
  }
}

#outputs.tf
o# Output the S3 bucket name
output "KKE_bucket_name" {
  description = "The name of the created S3 bucket"
  value       = aws_s3_bucket.devops_lifecycle_bucket.bucket
}
