provider "aws" {
  region = "us-east-1"
}

resource "aws_iam_user" "this" {
  name = var.KKE_USER_NAME

  provisioner "local-exec" {
    command = "echo 'KKE ${var.KKE_USER_NAME} has been created successfully!' >> /home/bob/terraform/KKE_user_created.log"
  }
}

#variables.tf
variable "KKE_USER_NAME" {
  description = "Name of the IAM user to be created"
  type        = string
}
#terraform.tfvars
#KKE_USER_NAME = "iamuser_jim"
#outputs.tf
output "kke_iam_user_name" {
  value = aws_iam_user.this.name
}

