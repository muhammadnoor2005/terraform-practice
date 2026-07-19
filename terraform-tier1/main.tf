# reading the latest ubuntu ami from aws marketplace
data "aws_ami" "ubuntu" {
  most_recent = true
  owners      = ["099720109477"]

  filter {
    name   = "name"
    values = ["ubuntu/images/hvm-ssd/ubuntu-jammy-22.04-amd64-server-*"]
  }
}

# Create a security group for the EC2 instance
resource "aws_security_group" "web_sg" {
  name        = "tier1-web-sg"
  description = "Allow SSH and HTTP/HTTPS traffic"

  ingress {
    description = "SSH"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = [var.allowed_ssh_cidr]
  }


  ingress {
    description = "HTTP"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    description = "HTTPS"
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    description = "All outbound traffic"
    from_port   = 0
    to_port     = 0
    protocol    = "-1" # -1 means all protocols
    cidr_blocks = ["0.0.0.0/0"]
  }


  tags = {
    Name = "tier1-web-sg"
  }
}

# Create an EC2 instance
resource "aws_instance" "frontend" {
  ami                    = data.aws_ami.ubuntu.id
  instance_type          = var.instance_type
  key_name               = var.key_name
  vpc_security_group_ids = [aws_security_group.web_sg.id]

  tags = {
    Name = "tier1-web-instance"
  }

  lifecycle {
    ignore_changes = [tags]
  }
}

# allocate elastic ip
resource "aws_eip" "web_eip" {
  domain = "vpc" # it specifies where the EIP is allocated, in this case, it's allocated in a VPC

  tags = {
    Name = "tier1-web-eip"
  }
}

resource "aws_eip_association" "web_eip_assoc" {
  instance_id   = aws_instance.frontend.id
  allocation_id = aws_eip.web_eip.id
}