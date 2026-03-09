data "http" "myip" {
  url = "https://checkip.amazonaws.com/"
}

resource "aws_security_group" "migration_rds_sg" {
  vpc_id = aws_vpc.migration_vpc.id

  ingress {
    from_port = 3306
    to_port = 3306
    protocol = "tcp"
    cidr_blocks = ["${chomp(data.http.myip.response_body)}/32"]
  }

  egress {
    from_port = 0
    to_port = 0
    protocol = "-1"
    cidr_blocks = ["0.0.0.0/0"]
    
  }

  tags = {
    Name = "Migration"
  }
}