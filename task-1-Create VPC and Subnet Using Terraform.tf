#main.tf
provider "aws" {
  region = "us-east-1"
}

# Create VPC
resource "aws_vpc" "datacenter_vpc" {
  cidr_block           = "10.0.0.0/16"
  enable_dns_support   = true
  enable_dns_hostnames = true

  tags = {
    Name = var.KKE_VPC_NAME
  }
}

# Create Subnet (with depends_on)
resource "aws_subnet" "datacenter_subnet" {
  vpc_id                  = aws_vpc.datacenter_vpc.id
  cidr_block              = "10.0.1.0/24"
  availability_zone       = "us-east-1a"
  map_public_ip_on_launch = true

  tags = {
    Name = var.KKE_SUBNET_NAME
  }

  depends_on = [aws_vpc.datacenter_vpc]
}

#variables.tf
variable "KKE_VPC_NAME" {
  description = "Name of the VPC"
  type        = string
}

variable "KKE_SUBNET_NAME" {
  description = "Name of the Subnet"
  type        = string
}

#outputs.tf
output "kke_vpc_name" {
  value = var.KKE_VPC_NAME
}

output "kke_subnet_name" {
  value = var.KKE_SUBNET_NAME
}

#terraform.tfvars
KKE_VPC_NAME     = "datacenter-vpc"
KKE_SUBNET_NAME  = "datacenter-subnet"
