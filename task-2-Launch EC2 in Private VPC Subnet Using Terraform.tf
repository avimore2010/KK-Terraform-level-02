# 'main.tf', 'variables.tf', or 'outputs.tf' file does not exist.
#main.tf 
provider "aws" {
  region = "us-east-1"
}

# VPC
resource "aws_vpc" "devops_priv_vpc" {
  cidr_block           = var.KKE_VPC_CIDR
  enable_dns_support   = true
  enable_dns_hostnames = true

  tags = {
    Name = "devops-priv-vpc"
  }
}

# Subnet (Auto-assign public IP: false by default)
resource "aws_subnet" "devops_priv_subnet" {
  vpc_id                  = aws_vpc.devops_priv_vpc.id
  cidr_block              = var.KKE_SUBNET_CIDR
  availability_zone       = "us-east-1a"
  map_public_ip_on_launch = false

  tags = {
    Name = "devops-priv-subnet"
  }

  depends_on = [aws_vpc.devops_priv_vpc]
}

# Security Group: Allow only internal VPC traffic
resource "aws_security_group" "devops_priv_sg" {
  name        = "devops-priv-sg"
  description = "Allow internal VPC traffic only"
  vpc_id      = aws_vpc.devops_priv_vpc.id

  ingress {
    description = "Allow internal VPC access"
    from_port   = 0
    to_port     = 65535
    protocol    = "tcp"
    cidr_blocks = [var.KKE_VPC_CIDR]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "devops-priv-sg"
  }
}

# EC2 Instance
resource "aws_instance" "devops_priv_ec2" {
  ami                    = "ami-0c2b8ca1dad447f8a" # Amazon Linux 2 (us-east-1)
  instance_type          = "t2.micro"
  subnet_id              = aws_subnet.devops_priv_subnet.id
  vpc_security_group_ids = [aws_security_group.devops_priv_sg.id]
  associate_public_ip_address = false
  key_name               = var.key_name

  tags = {
    Name = "devops-priv-ec2"
  }

  depends_on = [aws_subnet.devops_priv_subnet]
}
#variables.tf
variable "KKE_VPC_CIDR" {
  description = "CIDR block for the VPC"
  default     = "10.0.0.0/16"
}

variable "KKE_SUBNET_CIDR" {
  description = "CIDR block for the private subnet"
  default     = "10.0.1.0/24"
}

variable "key_name" {
  description = "Name of the EC2 key pair"
  type        = string
}

#output.tf
output "KKE_vpc_name" {
  value = aws_vpc.devops_priv_vpc.tags["Name"]
}

output "KKE_subnet_name" {
  value = aws_subnet.devops_priv_subnet.tags["Name"]
}

output "KKE_ec2_private" {
  value = aws_instance.devops_priv_ec2.tags["Name"]
}

#terraform.tfvars
#key_name = "your-existing-keypair-name"
