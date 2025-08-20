#main.tf
provider "aws" {
  region = "us-east-1"
}

# Retrieve latest Amazon Linux 2 AMI
data "aws_ami" "amazon_linux_2" {
  most_recent = true
  owners      = ["amazon"]

  filter {
    name   = "name"
    values = ["amzn2-ami-hvm-*-x86_64-gp2"]
  }
}

# Launch EC2 instances with count
resource "aws_instance" "nautilus_instances" {
  count         = var.KKE_INSTANCE_COUNT
  ami           = local.AMI_ID
  instance_type = var.KKE_INSTANCE_TYPE
  key_name      = var.KKE_KEY_NAME

  tags = {
    Name = "${var.KKE_INSTANCE_PREFIX}-${count.index + 1}"
  }
}
#variables.tf
variable "KKE_INSTANCE_COUNT" {
  description = "Number of EC2 instances to launch"
  type        = number
}

variable "KKE_INSTANCE_TYPE" {
  description = "Type of EC2 instance"
  type        = string
}

variable "KKE_KEY_NAME" {
  description = "Key pair name for EC2 instance"
  type        = string
}

variable "KKE_INSTANCE_PREFIX" {
  description = "Prefix for naming EC2 instances"
  type        = string
}
#locals.tf
locals {
  AMI_ID = data.aws_ami.amazon_linux_2.id
}

#outputs.tf
output "kke_instance_names" {
  value = [for i in aws_instance.nautilus_instances : i.tags["Name"]]
}


#terraform.tfvars
KKE_INSTANCE_COUNT  = 3
KKE_INSTANCE_TYPE   = "t2.micro"
KKE_KEY_NAME        = "nautilus-key"
KKE_INSTANCE_PREFIX = "nautilus-instance"
