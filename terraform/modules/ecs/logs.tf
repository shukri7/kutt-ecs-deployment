resource "aws_cloudwatch_log_group" "kutt" {
  name              = "/ecs/kutt"
  retention_in_days = 7
}