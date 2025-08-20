resource "aws_s3_bucket" "wordpress_bucket" {
  bucket = "xfusion-s3-22450"
}

resource "aws_s3_bucket_acl" "wordpress_bucket_acl" {
  bucket = aws_s3_bucket.wordpress_bucket.id
  acl    = "private"
}

# Create new private S3 bucket
resource "aws_s3_bucket" "new_bucket" {
  bucket = var.KKE_BUCKET

  tags = {
    Name = var.KKE_BUCKET
  }

  force_destroy = true
}

# Set ACL to private (default behavior but explicitly defined here)
resource "aws_s3_bucket_acl" "bucket_acl" {
  bucket = aws_s3_bucket.new_bucket.id
  acl    = "private"
}

# Sync data from existing bucket to new bucket using AWS CLI
resource "null_resource" "sync_s3_data" {
  provisioner "local-exec" {
    command = "aws s3 sync s3://xfusion-s3-22450 s3://${var.KKE_BUCKET}"
  }

  depends_on = [aws_s3_bucket.new_bucket]
}
#variables.tf
variable "KKE_BUCKET" {
  description = "Name of the new S3 bucket to be created"
  type        = string
}

#outputs.tf
output "new_kke_bucket_name" {
  description = "The name of the new S3 bucket created"
  value       = aws_s3_bucket.new_bucket.bucket
}

output "new_kke_bucket_acl" {
  description = "The ACL of the new S3 bucket"
  value       = aws_s3_bucket_acl.bucket_acl.acl
}

#terraform.tfvars
#KKE_BUCKET = "xfusion-sync-19007"