resource "aws_ecs_service" "kutt" {
  name            = "kutt-service"
  cluster         = aws_ecs_cluster.kutt.id
  task_definition = aws_ecs_task_definition.kutt.arn
  desired_count   = 1
  launch_type     = "FARGATE"


  network_configuration {
    subnets          = var.private_subnet_ids
    security_groups  = [var.ecs_sg_id]
    assign_public_ip = false

  }

  load_balancer {
    target_group_arn = var.target_group_arn
    container_name   = "kutt"
    container_port   = 3000
  }
  lifecycle {
    ignore_changes = [task_definition]
  }

}
