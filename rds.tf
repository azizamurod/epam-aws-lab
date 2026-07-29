# lab3

resource "aws_db_subnet_group" "ghost" {
  name        = "ghost"
  description = "Ghost database subnet group"

  subnet_ids = values(aws_subnet.private_db)[*].id

  tags = {
    Name = "ghost"
  }
}

resource "aws_db_instance" "ghost" {
  identifier = "ghost"

  engine         = "mysql"
  engine_version = "8.0"

  instance_class = "db.t3.micro"

  allocated_storage = 20
  storage_type      = "gp2"

  db_name  = "ghost"
  username = "ghost"

  password = random_password.db.result

  db_subnet_group_name   = aws_db_subnet_group.ghost.name
  vpc_security_group_ids = [aws_security_group.mysql.id]

  publicly_accessible = false
  skip_final_snapshot = true

  tags = {
    Name = "ghost"
  }
}
