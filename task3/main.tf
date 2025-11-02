terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "5.99.1"
    }
  }
}
provider "aws" {
  region = var.REGION
}

# Lookup a recent Amazon Linux 2 AMI
data "aws_ami" "latest_amazon_linux2" {
  most_recent = true
  owners      = ["amazon"]

  filter {
    name   = "name"
    values = ["amzn2-ami-hvm-*-x86_64-gp2"]
  }
}
#==========================================
# Create VPC
resource "aws_vpc" "trial_vpc" {
  cidr_block           = "${var.VPC_START_IP}/${var.NETWORK_BITS}"
  enable_dns_hostnames = true
  enable_dns_support   = true
  tags = {
    Name     = "${var.RESOURCE_PREFIX}-vpc"
    RoleType = "infra"
  }
}

resource "aws_internet_gateway" "public_internet_gateway" {
  depends_on = [aws_vpc.trial_vpc]
  vpc_id     = aws_vpc.trial_vpc.id
  tags = {
    Name     = "${var.RESOURCE_PREFIX}-public-internet-gateway"
    RoleType = "infra"
  }
}

resource "aws_subnet" "public_subnet" {
  depends_on              = [aws_vpc.trial_vpc]
  vpc_id                  = aws_vpc.trial_vpc.id
  cidr_block              = var.PUBLIC_SUBNET_CIDR
  map_public_ip_on_launch = true
  availability_zone       = "${var.REGION}a"
  tags = {
    Name     = "${var.RESOURCE_PREFIX}-public-subnet"
    RoleType = "infra"
  }
}

resource "aws_subnet" "private_subnet" {
  depends_on        = [aws_vpc.trial_vpc]
  vpc_id            = aws_vpc.trial_vpc.id
  cidr_block        = var.PRIVATE_SUBNET_CIDR
  availability_zone = "${var.REGION}b"
  tags = {
    Name     = "${var.RESOURCE_PREFIX}-private-subnet"
    RoleType = "infra"
  }
}

resource "aws_route_table" "public_route_table" {
  depends_on = [aws_vpc.trial_vpc]
  vpc_id     = aws_vpc.trial_vpc.id
  tags = {
    Name     = "${var.RESOURCE_PREFIX}-public-rt"
    RoleType = "infra"
  }
}

resource "aws_route" "public_route" {
  depends_on             = [aws_route_table.public_route_table, aws_internet_gateway.public_internet_gateway]
  destination_cidr_block = "0.0.0.0/0"
  gateway_id             = aws_internet_gateway.public_internet_gateway.id
  route_table_id         = aws_route_table.public_route_table.id
}

resource "aws_route_table_association" "subnet_route_table_association" {
  depends_on     = [aws_route_table.public_route_table, aws_subnet.public_subnet]
  subnet_id      = aws_subnet.public_subnet.id
  route_table_id = aws_route_table.public_route_table.id
}

resource "aws_eip" "nat_eip" {
  depends_on = [aws_internet_gateway.public_internet_gateway]
  domain     = "vpc"
  tags = {
    Name     = "${var.RESOURCE_PREFIX}-nat-eip"
    RoleType = "infra"
  }
}
resource "aws_nat_gateway" "private_nat_gateway" {
  depends_on    = [aws_subnet.public_subnet, aws_internet_gateway.public_internet_gateway]
  allocation_id = aws_eip.nat_eip.id
  subnet_id     = aws_subnet.public_subnet.id
  tags = {
    Name     = "${var.RESOURCE_PREFIX}-private-nat-gateway"
    RoleType = "infra"
  }
}

# Private Route table -> NAT Gateway
resource "aws_route_table" "private_route_table" {
  depends_on = [aws_vpc.trial_vpc]
  vpc_id     = aws_vpc.trial_vpc.id
  tags = {
    Name     = "${var.RESOURCE_PREFIX}-private-rt"
    RoleType = "infra"
  }
}

resource "aws_route" "private_nat_route" {
  depends_on             = [aws_route_table.private_route_table, aws_nat_gateway.private_nat_gateway]
  destination_cidr_block = "0.0.0.0/0"
  route_table_id         = aws_route_table.private_route_table.id
  nat_gateway_id         = aws_nat_gateway.private_nat_gateway.id
}

resource "aws_route_table_association" "private_subnet_route_table_association" {
  depends_on     = [aws_route_table.private_route_table, aws_subnet.private_subnet]
  subnet_id      = aws_subnet.private_subnet.id
  route_table_id = aws_route_table.private_route_table.id
}

# Security Groups
resource "aws_security_group" "web_app_sg" {
  name        = "${var.RESOURCE_PREFIX}-web-app-sg"
  description = "Security group for web application servers"
  vpc_id      = aws_vpc.trial_vpc.id

  # Inbound rule to allow HTTP(s) and SSH traffic from anywhere
  ingress {
    description      = "HTTP"
    from_port        = 80
    to_port          = 80
    protocol         = "tcp"
    cidr_blocks      = ["0.0.0.0/0"]
    ipv6_cidr_blocks = ["::/0"]
  }
  ingress {
    description      = "HTTP"
    from_port        = 443
    to_port          = 443
    protocol         = "tcp"
    cidr_blocks      = ["0.0.0.0/0"]
    ipv6_cidr_blocks = ["::/0"]
  }
  ingress {
    description      = "HTTP"
    from_port        = 22
    to_port          = 22
    protocol         = "tcp"
    cidr_blocks      = ["0.0.0.0/0"]
    ipv6_cidr_blocks = ["::/0"]
  }

  # Outbound rules
  egress {
    description      = "Allow all outbound traffic"
    from_port        = 0
    to_port          = 0
    protocol         = "-1"
    cidr_blocks      = ["0.0.0.0/0"]
    ipv6_cidr_blocks = ["::/0"]
  }

  tags = {
    Name     = "${var.RESOURCE_PREFIX}-web-app-sg"
    RoleType = "infra"
  }
}
resource "aws_security_group" "db_sg" {
  name        = "${var.RESOURCE_PREFIX}-db-sg"
  description = "Allow DB access from web servers only"
  vpc_id      = aws_vpc.trial_vpc.id

  ingress {
    description = "Postgres from web servers"
    from_port   = var.DB_PORT
    to_port     = var.DB_PORT
    protocol    = "tcp"
    security_groups = [aws_security_group.web_app_sg.id]
  }
  ingress {
    description = "Postgres from web servers"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    security_groups = [aws_security_group.web_app_sg.id]
  }
  ingress {
    description = "Postgres from web servers"
    from_port   = 8080
    to_port     = 8080
    protocol    = "tcp"
    security_groups = [aws_security_group.web_app_sg.id]
  }
  ingress {
    description = "Postgres from web servers"
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    security_groups = [aws_security_group.web_app_sg.id]
  }
  ingress {
    from_port   = -1
    to_port     = -1
    protocol    = "icmp"
    security_groups = [aws_security_group.web_app_sg.id]
    description = "Allow ICMP (ping) from web EC2"
  }

  egress {
    description = "Allow all outbound from DB (can be restricted)"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "${var.RESOURCE_PREFIX}-db-sg"
  }
}

# EC2 Instances
# Web server (public subnet)
resource "tls_private_key" "ssh_private_key" {
  algorithm = "RSA"
  rsa_bits  = 4096
}
resource "aws_key_pair" "ssh_public_key" {
  key_name = var.SSH_KEY_NAME
  public_key = tls_private_key.ssh_private_key.public_key_openssh
  provisioner "local-exec" {    # Generate "terraform-key-pair.pem" in current directory
    command = <<-EOT
      echo '${tls_private_key.ssh_private_key.private_key_pem}' > ./'${var.SSH_KEY_NAME}'.pem
      chmod 0400 ./'${var.SSH_KEY_NAME}'.pem
    EOT
  }
}

resource "aws_instance" "web" {
  ami                         = data.aws_ami.latest_amazon_linux2.id
  instance_type               = var.WEB_INSTANCE_TYPE
  subnet_id                   = aws_subnet.public_subnet.id
  associate_public_ip_address = true
  key_name                    = var.SSH_KEY_NAME
  vpc_security_group_ids      = [aws_security_group.web_app_sg.id]
  tags = {
    Name = "${var.RESOURCE_PREFIX}-web"
  }

  user_data = <<-EOF
              #!/bin/bash
              yum update -y
              amazon-linux-extras install nginx1 -y || yum install -y nginx
              systemctl enable nginx
              systemctl start nginx
              echo "<h1>Web server from Terraform: ${var.RESOURCE_PREFIX}</h1>" > /usr/share/nginx/html/index.html
              EOF
}

# DB server (private subnet) - for demo only (not RDS). No public IP.
resource "aws_instance" "db" {
  ami                         = data.aws_ami.latest_amazon_linux2.id
  instance_type               = var.DB_INSTANCE_TYPE
  subnet_id                   = aws_subnet.private_subnet.id
  associate_public_ip_address = false
  key_name                    = var.SSH_KEY_NAME
  vpc_security_group_ids      = [aws_security_group.db_sg.id]
  tags = {
    Name = "${var.RESOURCE_PREFIX}-db"
  }

  user_data = <<-EOF
              #!/bin/bash
              yum update -y
              # Example: install postgresql server (if desired)
              yum install -y postgresql-server
              # disable access from internet. DB listens only on private IP by default
              EOF
}
