resource "aws_db_instance" "migration_db" {
  allocated_storage = 10
  engine = "mysql"
  engine_version = "8.0"
  instance_class = "db.t4g.micro"
  db_name = "ecommerce_aws"
  username = "admin"
  password = var.db_password

  db_subnet_group_name = aws_db_subnet_group.migration_subnet_group.name
  vpc_security_group_ids = [aws_security_group.migration_rds_sg.id]

  publicly_accessible = true
  skip_final_snapshot = true

  tags = {
    Name = "Migration"
  }
}

output "rds_endpoint" {
  value = aws_db_instance.migration_db.endpoint
}