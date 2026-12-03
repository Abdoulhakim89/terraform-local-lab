terraform {
  required_providers {
    aws = {
        source = "hashicorp/aws"
        version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = var.region
}

data "aws_ami" "instance_ami" {
  most_recent = true
  owners = [ "amazon" ]

  filter {
    name = "name"
    values = [ "al2023-ami-2023.*-x86_64" ]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }
}

resource "aws_instance" "my_instance" {
  ami = data.aws_ami.instance_ami.id
  instance_type = var.instance_type
  tags = {
    environment = var.environment
    name = var.name_tag
  }
  
}

resource "aws_s3_bucket" "my_bucket" {
  bucket = "${var.project_name}-tf-2026"
  tags = {
    name = var.name_tag
    environment = var.environment
  }
}