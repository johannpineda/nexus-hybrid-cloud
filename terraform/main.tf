terraform {
  required_version = ">= 1.6"
  required_providers {
    aws = { source = "hashicorp/aws", version = "~> 5.0" }
  }
}
provider "aws" { region = var.region }
variable "region" { default = "us-east-1" }
variable "admin_cidr" { type = string }
variable "key_name" { type = string }
data "aws_ami" "ubuntu" {
  most_recent = true
  owners = ["099720109477"]
  filter {
    name = "name"
    values = ["ubuntu/images/hvm-ssd-gp3/ubuntu-noble-24.04-amd64-server-*"]
  }
}
resource "aws_vpc" "lab" {
  cidr_block = "10.42.0.0/16"
  enable_dns_hostnames = true
  tags = { Name = "nexus-lab" }
}
resource "aws_subnet" "lab" {
  vpc_id = aws_vpc.lab.id
  cidr_block = "10.42.1.0/24"
  map_public_ip_on_launch = true
}
resource "aws_internet_gateway" "lab" { vpc_id = aws_vpc.lab.id }
resource "aws_route_table" "lab" {
  vpc_id = aws_vpc.lab.id
  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.lab.id
  }
}
resource "aws_route_table_association" "lab" {
  subnet_id = aws_subnet.lab.id
  route_table_id = aws_route_table.lab.id
}
resource "aws_security_group" "lab" {
  vpc_id = aws_vpc.lab.id
  ingress {
    from_port = 22
    to_port = 22
    protocol = "tcp"
    cidr_blocks = [var.admin_cidr]
  }
  egress {
    from_port = 0
    to_port = 0
    protocol = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}
resource "aws_instance" "lab" {
  ami = data.aws_ami.ubuntu.id
  instance_type = "t3.micro"
  subnet_id = aws_subnet.lab.id
  vpc_security_group_ids = [aws_security_group.lab.id]
  key_name = var.key_name
  metadata_options { http_tokens = "required" }
  root_block_device { encrypted = true }
  tags = { Name = "nexus-cloud", Environment = "lab" }
}
output "public_ip" { value = aws_instance.lab.public_ip }
