variable "region" {
  description = "Default region for the provider"
  type = string
  default = "us-east-1"
}

variable "project_name" {
  type = string
  default = "EX-1"
}

variable "environment" {
  type = string
  default = "UAT"
}

variable "instance_type" {
  type = string
  default = "t2.micro"
}

variable "name_tag" {
  type = string
  default = "web-01"
}
