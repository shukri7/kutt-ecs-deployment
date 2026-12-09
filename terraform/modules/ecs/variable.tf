variable "db_secret_arn" {
  type = string
}

variable "db_host" {
  type = string
}

variable "private_subnet_ids" {
  type = list(string)
}
variable "ecs_sg_id" {
  type = string
}

variable "target_group_arn" {
  type = string
}