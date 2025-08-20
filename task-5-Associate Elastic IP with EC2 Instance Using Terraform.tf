#main.tf
provider "aws" {
  region = "us-east-1"
}

# Get latest Ubuntu AMI (Ubuntu 22.04 LTS)
data "aws_ami" "ubuntu" {
  most_recent = true
  owners      = ["099720109477"] # Canonical

  filter {
    name   = "name"
    values = ["ubuntu/images/hvm-ssd/ubuntu-jammy-22.04-amd64-server-*"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }
}

# EC2 Instance
resource "aws_instance" "nautilus_ec2" {
  ami           = data.aws_ami.ubuntu.id
  instance_type = "t2.micro"
  key_name      = "nautilus-key"  # Replace with your actual key name

  tags = {
    Name = "nautilus-ec2"
  }
}

# Allocate Elastic IP
resource "aws_eip" "nautilus_eip" {
  instance = aws_instance.nautilus_ec2.id
  vpc      = true

  tags = {
    Name = "nautilus-eip"
  }

  depends_on = [aws_instance.nautilus_ec2]
}

#outputs.tf
output "KKE_instance_name" {
  value = aws_instance.nautilus_ec2.tags["Name"]
}

output "KKE_eip" {
  value = aws_eip.nautilus_eip.public_ip
}
