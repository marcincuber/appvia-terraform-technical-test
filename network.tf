locals {
  tags = merge(var.tags, { "Name" = "terraform-test-${var.name}-webapp" })
}

resource "aws_vpc" "main" {
  cidr_block = var.vpc_cidr
  tags       = local.tags
}

resource "aws_internet_gateway" "main" {
  vpc_id = aws_vpc.main.id
  tags   = local.tags
}

resource "aws_route_table" "main" {
  vpc_id = aws_vpc.main.id
  tags   = local.tags

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.main.id
  }
}

locals {
  subnets = {
    "sub-1" = {
      "cidr" = "172.16.0.0/24"
      "az"   = "eu-west-2a"
    },
    "sub-2" = {
      "cidr" = "172.16.1.0/24"
      "az"   = "eu-west-2b"
    },
    "sub-3" = {
      "cidr" = "172.16.2.0/24"
      "az"   = "eu-west-2c"
    }
  }
}

resource "aws_subnet" "subnet_2" {
  for_each = local.subnets

  vpc_id            = aws_vpc.main.id
  cidr_block        = each.value["cidr"]
  availability_zone = each.value["az"]
  tags              = merge(var.tags, { "Name" = "terraform-test-${var.name}-${each.value["az"]}" })
}

resource "aws_route_table_association" "subnet_2" {
  for_each = aws_subnet.subnet_2

  subnet_id      = each.value.id
  route_table_id = aws_route_table.main.id
}

# DRY - Create a subnet per AZ
resource "aws_subnet" "subnet_2a" {
  vpc_id            = aws_vpc.main.id
  cidr_block        = "172.16.0.0/24"
  availability_zone = "eu-west-2a"
  tags              = merge(var.tags, { "Name" = "terraform-test-${var.name}-eu-west-2a" })
}

resource "aws_route_table_association" "subnet_2a" {
  subnet_id      = aws_subnet.subnet_2a.id
  route_table_id = aws_route_table.main.id
}

resource "aws_subnet" "subnet_2b" {
  vpc_id            = aws_vpc.main.id
  cidr_block        = "172.16.1.0/24"
  availability_zone = "eu-west-2b"
  tags              = merge(var.tags, { "Name" = "terraform-test-${var.name}-eu-west-2b" })
}

resource "aws_route_table_association" "subnet_2b" {
  subnet_id      = aws_subnet.subnet_2b.id
  route_table_id = aws_route_table.main.id
}

resource "aws_subnet" "subnet_2c" {
  vpc_id            = aws_vpc.main.id
  cidr_block        = "172.16.2.0/24"
  availability_zone = "eu-west-2c"
  tags              = merge(var.tags, { "Name" = "terraform-test-${var.name}-eu-west-2c" })
}

resource "aws_route_table_association" "subnet_2c" {
  subnet_id      = aws_subnet.subnet_2c.id
  route_table_id = aws_route_table.main.id
}
