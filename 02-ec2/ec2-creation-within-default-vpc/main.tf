// data blocks are for reading existing infrastructure
data "aws_ami" "amazon_linux" {
  most_recent = true
  owners      = ["amazon"]


  filter {
    name   = "name"
    values = ["amzn2-ami-hvm-*-x86_64-gp2"]
  }
}


// Get exisitng vpc details
data "aws_vpc" "default" {
  default = true
}

// Get existing SG details in that specific vpc
data "aws_security_group" "existing"{
    name = "my-security-group"
    vpc_id = data.aws_vpc.default.id
}

// resource blocks are for creating and managing infrastructure
resource "aws_instance" "first" {
  ami           = data.aws_ami.amazon_linux.id
  instance_type = "t3.micro"
  key_name      = "my-kp"
  vpc_security_group_ids = [data.aws_security_group.existing.id]

  tags = {
    Name = "terraform-ec2-instance"
  }
}

