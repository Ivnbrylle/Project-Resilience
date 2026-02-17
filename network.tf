# 1. VPC Definition
resource "aws_vpc" "main" {
  cidr_block           = var.vpc_cidr
  enable_dns_hostnames = true
  tags                 = { Name = "Resilience-VPC" }
}

# 2. Availability Zones Data Source
data "aws_availability_zones" "available" {}

# 3. SUBNET DEFINITIONS

# Public Subnets
resource "aws_subnet" "public" {
  count                   = length(var.public_subnets)
  vpc_id                  = aws_vpc.main.id
  cidr_block              = var.public_subnets[count.index]
  availability_zone       = data.aws_availability_zones.available.names[count.index]
  map_public_ip_on_launch = true
  tags                    = { Name = "Public-Subnet-${count.index + 1}" }
}

# Private App Subnets
resource "aws_subnet" "private_app" {
  count             = length(var.private_subnets)
  vpc_id            = aws_vpc.main.id
  cidr_block        = var.private_subnets[count.index]
  availability_zone = data.aws_availability_zones.available.names[count.index]
  tags              = { Name = "Private-App-Subnet-${count.index + 1}" }
}

# Private DB Subnets
resource "aws_subnet" "private_db" {
  count             = length(var.private_subnets)
  vpc_id            = aws_vpc.main.id
  # Dynamic CIDR for DB tier (10.0.5.0/24, 10.0.6.0/24)
  cidr_block        = "10.0.${count.index + 5}.0/24"
  availability_zone = data.aws_availability_zones.available.names[count.index]
  tags              = { Name = "Private-DB-Subnet-${count.index + 1}" }
}

# 4. GATEWAYS
resource "aws_internet_gateway" "igw" {
  vpc_id = aws_vpc.main.id
  tags   = { Name = "Resilience-IGW" }
}

resource "aws_eip" "nat_eip" {
  domain = "vpc"
  tags   = { Name = "Resilience-NAT-EIP" }
}

resource "aws_nat_gateway" "nat" {
  allocation_id = aws_eip.nat_eip.id
  subnet_id     = aws_subnet.public[0].id
  tags          = { Name = "Resilience-NAT-GW" }
  depends_on    = [aws_internet_gateway.igw]
}

# 5. ROUTE TABLES
resource "aws_route_table" "public_rt" {
  vpc_id = aws_vpc.main.id
  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.igw.id
  }
  tags = { Name = "Public-Route-Table" }
}

resource "aws_route_table" "private_rt" {
  vpc_id = aws_vpc.main.id
  route {
    cidr_block     = "0.0.0.0/0"
    nat_gateway_id = aws_nat_gateway.nat.id
  }
  tags = { Name = "Private-Route-Table" }
}

# 6. ROUTE TABLE ASSOCIATIONS
resource "aws_route_table_association" "public_assoc" {
  count          = length(var.public_subnets)
  subnet_id      = aws_subnet.public[count.index].id
  route_table_id = aws_route_table.public_rt.id
}

resource "aws_route_table_association" "app_assoc" {
  count          = length(aws_subnet.private_app)
  subnet_id      = aws_subnet.private_app[count.index].id
  route_table_id = aws_route_table.private_rt.id
}

resource "aws_route_table_association" "db_assoc" {
  count          = length(aws_subnet.private_db)
  subnet_id      = aws_subnet.private_db[count.index].id
  route_table_id = aws_route_table.private_rt.id
}