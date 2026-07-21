# This project is a small, intentionally readable AWS lab. Each resource uses
# count so `terraform plan` is safe until create_ec2 is explicitly enabled.

locals {
  name_prefix = "${var.project_name}-${var.environment}"
  server_name = coalesce(var.instance_name, "${local.name_prefix}-server")

  common_tags = {
    Project     = var.project_name
    Environment = var.environment
    ManagedBy   = "Terraform"
    LearningLab = "true"
  }
}

# Data sources read existing information from AWS. The AMI is looked up instead
# of hard-coded, which makes the example portable across AWS regions.
data "aws_ami" "amazon_linux" {
  count       = var.create_ec2 ? 1 : 0
  most_recent = true
  owners      = ["amazon"]

  filter {
    name   = "name"
    values = ["al2023-ami-*-x86_64"]
  }

  filter {
    name   = "architecture"
    values = ["x86_64"]
  }
}

resource "aws_vpc" "learning" {
  count                = var.create_ec2 ? 1 : 0
  cidr_block           = var.vpc_cidr
  enable_dns_hostnames = true
  enable_dns_support   = true

  tags = { Name = "${local.name_prefix}-vpc" }
}

resource "aws_internet_gateway" "learning" {
  count  = var.create_ec2 ? 1 : 0
  vpc_id = aws_vpc.learning[0].id

  tags = { Name = "${local.name_prefix}-igw" }
}

resource "aws_subnet" "public" {
  count                   = var.create_ec2 ? 1 : 0
  vpc_id                  = aws_vpc.learning[0].id
  cidr_block              = var.public_subnet_cidr
  availability_zone       = "${var.region}a"
  map_public_ip_on_launch = true

  tags = { Name = "${local.name_prefix}-public-subnet" }
}

resource "aws_route_table" "public" {
  count  = var.create_ec2 ? 1 : 0
  vpc_id = aws_vpc.learning[0].id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.learning[0].id
  }

  tags = { Name = "${local.name_prefix}-public-rt" }
}

resource "aws_route_table_association" "public" {
  count          = var.create_ec2 ? 1 : 0
  subnet_id      = aws_subnet.public[0].id
  route_table_id = aws_route_table.public[0].id
}

resource "aws_security_group" "server" {
  count       = var.create_ec2 ? 1 : 0
  name_prefix = "${local.name_prefix}-server-"
  description = "Security group for the Terraform learning EC2 instance"
  vpc_id      = aws_vpc.learning[0].id

  dynamic "ingress" {
    for_each = var.allow_ssh ? [var.ssh_ingress_cidr] : []
    content {
      description = "SSH from the learner's IP only"
      from_port   = 22
      to_port     = 22
      protocol    = "tcp"
      cidr_blocks = [ingress.value]
    }
  }

  # Outbound access permits package updates on the instance. There is no
  # inbound traffic unless allow_ssh is explicitly turned on.
  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = { Name = "${local.name_prefix}-server-sg" }
}

resource "aws_instance" "server" {
  count                       = var.create_ec2 ? 1 : 0
  ami                         = data.aws_ami.amazon_linux[0].id
  instance_type               = var.instance_type
  subnet_id                   = aws_subnet.public[0].id
  vpc_security_group_ids      = [aws_security_group.server[0].id]
  associate_public_ip_address = true

  metadata_options {
    http_tokens = "required" # Require IMDSv2.
  }

  tags = { Name = local.server_name }
}
