
resource "aws_s3_bucket" "secure_bucket" {
  bucket = var.KKE_BUCKET_NAME

  lifecycle {
    prevent_destroy = true
  }

  tags = {
    Name = var.KKE_BUCKET_NAME
    Environment = "secure"
  }
}

#variables.tf
variable "KKE_BUCKET_NAME" {
  description = "Name of the S3 bucket to be created"
  type        = string
}
#outputs.tf
output "s3_bucket_name" {
  value       = aws_s3_bucket.secure_bucket.bucket
  description = "The name of the created S3 bucket"
}

#terraform.tfvars
KKE_BUCKET_NAME = "devops-s3-26976"