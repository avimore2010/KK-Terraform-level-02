#main.tf
# Provision EC2 instance
resource "aws_instance" "ec2" {
  ami           = "ami-0c101f26f147fa7fd"
  instance_type = "t2.micro"
  vpc_security_group_ids = [
    "sg-0c39b4e1df999bbc6"
  ]

  tags = {
    Name = "devops-ec2"
  }
}
# Create AMI from existing instance
resource "aws_ami_from_instance" "devops_ec2_ami" {
  name               = "devops-ec2-ami"
  source_instance_id = aws_instance.ec2.id
  lifecycle {
    create_before_destroy = true
  }

  tags = {
    Name = "devops-ec2-ami"
  }
}

# Launch a new EC2 instance from the created AMI
resource "aws_instance" "devops_ec2_new" {
  ami           = aws_ami_from_instance.devops_ec2_ami.id
  instance_type = "t2.micro"


  tags = {
    Name = "devops-ec2-new"
  }

  depends_on = [aws_ami_from_instance.devops_ec2_ami]
}
#outputs.tf
output "KKE_ami_id" {
  description = "AMI ID created from devops-ec2"
  value       = aws_ami_from_instance.devops_ec2_ami.id
}

output "KKE_new_instance_id" {
  description = "ID of the new EC2 instance launched from AMI"
  value       = aws_instance.devops_ec2_new.id
}
