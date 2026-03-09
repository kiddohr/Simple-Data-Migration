resource "aws_vpc" "migration_vpc" {
  cidr_block = "10.0.0.0/16"

  enable_dns_support = true
  enable_dns_hostnames = true

  tags = {
    Name = "Migration"
  }
}

resource "aws_subnet" "migration_subnet_a" {
  vpc_id = aws_vpc.migration_vpc.id
  cidr_block = "10.0.1.0/24"
  availability_zone = "us-east-1a"

  map_public_ip_on_launch = true

  tags = {
    Name = "Migration"
  }
}
resource "aws_subnet" "migration_subnet_b" {
  vpc_id = aws_vpc.migration_vpc.id
  cidr_block = "10.0.2.0/24"
  availability_zone = "us-east-1b"

  map_public_ip_on_launch = true

  tags = {
    Name = "Migration"
  }
}

resource "aws_route_table" "migration_routetable" {
  vpc_id = aws_vpc.migration_vpc.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.migration_igw.id
  }
}

resource "aws_route_table_association" "migration_rt_ass_a" {
  subnet_id = aws_subnet.migration_subnet_a.id
  route_table_id = aws_route_table.migration_routetable.id
}

resource "aws_route_table_association" "migration_rt_ass_b" {
  subnet_id = aws_subnet.migration_subnet_b.id
  route_table_id = aws_route_table.migration_routetable.id
}

resource "aws_internet_gateway" "migration_igw" {
  vpc_id = aws_vpc.migration_vpc.id

  tags = {
    Name = "Migration"
  }
}

resource "aws_db_subnet_group" "migration_subnet_group" {
  subnet_ids = [aws_subnet.migration_subnet_a.id,aws_subnet.migration_subnet_b.id]

  tags = {
    Name = "Migration"
  }
}

