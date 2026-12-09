output "alb_sg_id" {
  description = "ID of alb sg"
  value       = aws_security_group.alb.id
}

output "ecs_sg_id" {
  description = "ID of ecs id"
  value       = aws_security_group.ecs.id
}

output "rds_sg_id" {
  description = "ID of rds id"
  value       = aws_security_group.rds.id
}