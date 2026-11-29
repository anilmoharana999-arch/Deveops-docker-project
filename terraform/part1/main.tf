
terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

# AWS Provider
provider "aws" {
  region = var.aws_region
}

# Get Ubuntu 22.04 AMI
data "aws_ami" "ubuntu" {
  most_recent = true
  owners      = ["099720109477"]

  filter {
    name   = "name"
    values = ["ubuntu/images/hvm-ssd/ubuntu-jammy-22.04-amd64-server-*"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }
}

# Security Group
resource "aws_security_group" "flask_express_sg" {
  name        = "${var.project_name}-sg"
  description = "Allow SSH and application traffic"
  vpc_id      = "vpc-0a8e23cb9ace26ba5"

  # SSH access
  ingress {
    description = "SSH"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = [var.allowed_ssh_cidr]
  }

  # Express frontend
  ingress {
    description = "Express Frontend"
    from_port   = 3000
    to_port     = 3000
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  # Flask backend
  ingress {
    description = "Flask Backend"
    from_port   = 5000
    to_port     = 5000
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  # Outbound traffic
  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "${var.project_name}-sg"
  }

  lifecycle {
    prevent_destroy = true
  }
}

# EC2 Instance
resource "aws_instance" "flask_express" {
  ami                    = data.aws_ami.ubuntu.id
  instance_type          = var.instance_type
  key_name               = var.key_name
  vpc_security_group_ids = [aws_security_group.flask_express_sg.id]

  user_data = <<-EOF
    #!/bin/bash
    set -e

    # Update system
    apt-get update -y
    apt-get upgrade -y

    # Install Python and required packages
    apt-get install -y python3 python3-pip python3-venv git curl

    # Install Node.js and npm
    curl -fsSL https://deb.nodesource.com/setup_20.x | bash -
    apt-get install -y nodejs

    # Clone GitHub project
    cd /home/ubuntu
    git clone https://github.com/anilmoharana999-arch/Deveops-docker-project.git

    # Setup Flask backend
    cd /home/ubuntu/Deveops-docker-project/backend

    python3 -m venv venv
    ./venv/bin/pip install -r requirements.txt

    # Start Flask backend
    nohup ./venv/bin/python app.py \
      > /var/log/flask-backend.log 2>&1 &

    # Setup Express frontend
    cd /home/ubuntu/Deveops-docker-project/frontend

    npm install

    # Start Express frontend
    BACKEND_URL=http://127.0.0.1:5000 \
      nohup npm start > /var/log/express-frontend.log 2>&1 &

    echo "Flask and Express deployment completed"
  EOF

  tags = {
    Name = "${var.project_name}-part1-server"
  }
}

# Outputs
output "ec2_public_ip" {
  description = "Public IP address of EC2"
  value       = aws_instance.flask_express.public_ip
}

output "frontend_url" {
  description = "Express frontend URL"
  value       = "http://${aws_instance.flask_express.public_ip}:3000"
}

output "backend_url" {
  description = "Flask backend URL"
  value       = "http://${aws_instance.flask_express.public_ip}:5000"
}




