output "db_address" {
  value = aws_db_instance.kutt.address
}

output "db_secret_arn" {
  value = aws_db_instance.kutt.master_user_secret[0].secret_arn
}