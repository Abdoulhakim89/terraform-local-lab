terraform {
  required_providers {
    aws = {
        source = "hashicorp/aws"
        version = "~> 5.0"
    }
  }
}

provider "aws" {
	region = "us-east-1"

}

resource "aws_vpc" "main" {

	cidr_block = "10.0.0.0/16"
	tags = {
		Name = "main-vpc"
	}
}

resource "aws_subnet" "public" {
	
	vpc_id = aws_vpc.main.id
	cidr_block = "10.0.1.0/24"
	availability_zone = "us-east-1a"
	map_public_ip_on_launch = true
	tags={
		Name = "public-subnet"
	}
}

resource "aws_internet_gateway" "igw" {
	vpc_id = aws_vpc.main.id
}

resource "aws_route_table" "public" {
	vpc_id = aws_vpc.main.id
	route {
		cidr_block = "0.0.0.0/0"
		gateway_id = aws_internet_gateway.igw.id
	}
}

resource "aws_route_table_association" "public_association" {
	subnet_id = aws_subnet.public.id
	route_table_id = aws_route_table.public.id
}


resource "aws_security_group" "web_sg" {
	name = "web-sg"
	description = "Allow inbound HTTP traffic"
	vpc_id = aws_vpc.main.id
	
	ingress {
		description = "Allow HTTP"
		from_port = "80"
		to_port = "80"
		protocol = "tcp"
		cidr_blocks = ["0.0.0.0/0"]
	}
	
	egress {
		from_port = "0"
		to_port = "0"
		protocol = "-1"
		cidr_blocks = ["0.0.0.0/0"]
	}
}

resource "aws_instance" "web-server" {
	ami = "ami-0c02fb55956c7d316"
	instance_type = "t2.micro"
	subnet_id = aws_subnet.public.id
	vpc_security_group_ids = [aws_security_group.web_sg.id]
	associate_public_ip_address = true
	key_name = "my_instance_key"
	
	user_data =  <<-EOF
			#!/bin/bash
			dnf install -y httpd
			echo "Just don't do it" > /var/www/html/index.html
			/usr/sbin/httpd -k start
			EOF
	tags = {
		Name = "Terraform-web"
	}
}
