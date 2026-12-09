output "target_group_arn" {
  value = aws_lb_target_group.kutt.arn
}

output "alb_dns_name" {
  value = aws_lb.kutt.dns_name
}