resource "aws_db_subnet_group" "kutt" {
  name       = "kutt-db-subnet"
  subnet_ids = var.private_subnet_ids

  tags = {
    Name = "kutt-db-subnets"
  }
}

resource "aws_db_instance" "kutt" {
  identifier                  = "kutt-postgres"
  allocated_storage           = 20
  db_name                     = "kutt"
  engine                      = "postgres"
  engine_version              = "17"
  instance_class              = "db.t4g.micro"
  username                    = "kuttadmin"
  manage_master_user_password = true
  db_subnet_group_name        = aws_db_subnet_group.kutt.name
  vpc_security_group_ids      = [var.rds_sg_id]
  publicly_accessible         = false
  storage_encrypted           = true
  skip_final_snapshot         = true
}