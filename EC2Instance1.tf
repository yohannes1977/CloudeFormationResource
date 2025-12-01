#configer the aws provider

terraform {
    required_version = ">= 1.0"
    required_providers {
        aws = {
            source  = "hashicorp/aws"
            version = "~> 4.0"
        }
    }
}

provider "aws" {
    region = var.aws_region
}

variable "aws_region" {
    description = "AWS region to create resources in"
    type        = string
    default     = "us-east-1"
}

variable "instance_type" {
    description = "EC2 instance type"
    type        = string
    default     = "t3.micro"
}

variable "key_name" {
    description = "(Optional) existing EC2 Key Pair name to allow SSH access"
    type        = string
    default     = ""
}

data "aws_ami" "amazon_linux_2" {
    most_recent = true
    owners      = ["amazon"]

    filter {
        name   = "name"
        values = ["amzn2-ami-hvm-*-x86_64-gp2"]
    }
}

resource "aws_security_group" "ssh_http" {
    name        = "allow_ssh_http"
    description = "Allow SSH and HTTP inbound"

    ingress {
        description = "SSH"
        from_port   = 22
        to_port     = 22
        protocol    = "tcp"
        cidr_blocks = ["0.0.0.0/0"]
    }

    ingress {
        description = "HTTP"
        from_port   = 80
        to_port     = 80
        protocol    = "tcp"
        cidr_blocks = ["0.0.0.0/0"]
    }

    egress {
        from_port   = 0
        to_port     = 0
        protocol    = "-1"
        cidr_blocks = ["0.0.0.0/0"]
    }
}

resource "aws_instance" "web" {
    ami           = data.aws_ami.amazon_linux_2.id
    instance_type = var.instance_type
    vpc_security_group_ids = [aws_security_group.ssh_http.id]

    dynamic "key_name" {
        for_each = var.key_name == "" ? [] : [var.key_name]
        content {
            key_name = key_name.value
        }
    }

    tags = {
        Name = "tf-ec2-instance"
    }
}

output "instance_public_ip" {
    description = "Public IP of the EC2 instance"
    value       = aws_instance.web.public_ip
}

output "instance_public_dns" {
    description = "Public DNS of the EC2 instance"
    value       = aws_instance.web.public_dns
}