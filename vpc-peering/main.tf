terraform {
  required_providers {
    aws = {
      source = "hashicorp/aws"
    }
  }
}

provider "aws" {
  region = "eu-west-1"
}

# VPC 1
resource "aws_vpc" "nextwork_1" {
  cidr_block           = "10.1.0.0/16"
  enable_dns_hostnames = true
  enable_dns_support   = true

  tags = {
    Name = "NextWork-1"
  }
}

# VPC 2
resource "aws_vpc" "nextwork_2" {
  cidr_block           = "10.2.0.0/16"
  enable_dns_hostnames = true
  enable_dns_support   = true

  tags = {
    Name = "NextWork-2"
  }
}

# Internet Gateways
resource "aws_internet_gateway" "igw_1" {
  vpc_id = aws_vpc.nextwork_1.id

  tags = {
    Name = "NextWork-1-IGW"
  }
}

resource "aws_internet_gateway" "igw_2" {
  vpc_id = aws_vpc.nextwork_2.id

  tags = {
    Name = "NextWork-2-IGW"
  }
}

# Public Subnets
resource "aws_subnet" "public_1" {
  vpc_id                  = aws_vpc.nextwork_1.id
  cidr_block              = "10.1.1.0/24"
  availability_zone       = "eu-west-1a"
  map_public_ip_on_launch = true

  tags = {
    Name = "NextWork-1-Public"
  }
}

resource "aws_subnet" "public_2" {
  vpc_id                  = aws_vpc.nextwork_2.id
  cidr_block              = "10.2.1.0/24"
  availability_zone       = "eu-west-1a"
  map_public_ip_on_launch = true

  tags = {
    Name = "NextWork-2-Public"
  }
}

# Route Tables
resource "aws_route_table" "public_1" {
  vpc_id = aws_vpc.nextwork_1.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.igw_1.id
  }

  route {
    cidr_block                = aws_vpc.nextwork_2.cidr_block
    vpc_peering_connection_id = aws_vpc_peering_connection.peering.id
  }

  tags = {
    Name = "NextWork-1-Public-RT"
  }
}

resource "aws_route_table" "public_2" {
  vpc_id = aws_vpc.nextwork_2.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.igw_2.id
  }

  route {
    cidr_block                = aws_vpc.nextwork_1.cidr_block
    vpc_peering_connection_id = aws_vpc_peering_connection.peering.id
  }

  tags = {
    Name = "NextWork-2-Public-RT"
  }
}

# Route Table Associations
resource "aws_route_table_association" "public_1" {
  subnet_id      = aws_subnet.public_1.id
  route_table_id = aws_route_table.public_1.id
}

resource "aws_route_table_association" "public_2" {
  subnet_id      = aws_subnet.public_2.id
  route_table_id = aws_route_table.public_2.id
}

# VPC Peering Connection
resource "aws_vpc_peering_connection" "peering" {
  peer_vpc_id = aws_vpc.nextwork_2.id
  vpc_id      = aws_vpc.nextwork_1.id
  auto_accept = true

  tags = {
    Name = "VPC 1 <> VPC 2"
  }
}

# Security Groups
resource "aws_security_group" "vpc_1" {
  name_prefix = "nextwork-1-sg"
  vpc_id      = aws_vpc.nextwork_1.id

  ingress {
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    from_port   = -1
    to_port     = -1
    protocol    = "icmp"
    cidr_blocks = [aws_vpc.nextwork_2.cidr_block]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "NextWork-1-SG"
  }
}

resource "aws_security_group" "vpc_2" {
  name_prefix = "nextwork-2-sg"
  vpc_id      = aws_vpc.nextwork_2.id

  ingress {
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    from_port   = -1
    to_port     = -1
    protocol    = "icmp"
    cidr_blocks = [aws_vpc.nextwork_1.cidr_block]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "NextWork-2-SG"
  }
}

# EC2 Instances
data "aws_ami" "amazon_linux" {
  most_recent = true
  owners      = ["amazon"]

  filter {
    name   = "name"
    values = ["amzn2-ami-hvm-*-x86_64-gp2"]
  }
}

resource "aws_instance" "instance_1" {
  ami                    = data.aws_ami.amazon_linux.id
  instance_type          = "t2.micro"
  subnet_id              = aws_subnet.public_1.id
  vpc_security_group_ids = [aws_security_group.vpc_1.id]

  tags = {
    Name = "Instance - NextWork VPC 1"
  }
}

resource "aws_instance" "instance_2" {
  ami                    = data.aws_ami.amazon_linux.id
  instance_type          = "t2.micro"
  subnet_id              = aws_subnet.public_2.id
  vpc_security_group_ids = [aws_security_group.vpc_2.id]

  tags = {
    Name = "Instance - NextWork VPC 2"
  }
}

# Outputs
output "vpc_1_id" {
  value = aws_vpc.nextwork_1.id
}

output "vpc_2_id" {
  value = aws_vpc.nextwork_2.id
}

output "instance_1_private_ip" {
  value = aws_instance.instance_1.private_ip
}

output "instance_2_private_ip" {
  value = aws_instance.instance_2.private_ip
}

output "instance_1_public_ip" {
  value = aws_instance.instance_1.public_ip
}

output "instance_2_public_ip" {
  value = aws_instance.instance_2.public_ip
}

output "peering_connection_id" {
  value = aws_vpc_peering_connection.peering.id
}