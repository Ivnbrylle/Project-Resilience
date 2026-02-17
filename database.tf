# 1. Group the private DB subnets together
resource "aws_db_subnet_group" "resilience_db_group" {
  name       = "resilience-db-subnet-group"
  # Using the splat operator to grab all private DB subnet IDs
  subnet_ids = aws_subnet.private_db[*].id

  tags = { Name = "Resilience-DB-Subnet-Group" }
}

# 2. Create the Resilient RDS MySQL Instance
resource "aws_db_instance" "resilience_db" {
  allocated_storage      = 20
  db_name                = "resilience_db"
  engine                 = "mysql"
  engine_version         = "8.0"
  instance_class         = "db.t3.micro" 
  username               = "admin"
  password               = "Resilience2026!" 
  
  db_subnet_group_name   = aws_db_subnet_group.resilience_db_group.name
  vpc_security_group_ids = [aws_security_group.db_sg.id]
  
  # Multi-AZ makes it resilient!
  multi_az               = true 
  skip_final_snapshot    = true

  tags = { Name = "Resilience-Database" }
}