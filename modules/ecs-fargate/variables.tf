variable "name" {
  description = "Name prefix applied to all resources created by this module."
  type        = string
}

variable "vpc_id" {
  description = "ID of the VPC where ECS resources and the ALB will live."
  type        = string
}

variable "public_subnet_ids" {
  description = "Public subnet IDs where the internet-facing ALB will be placed. Provide at least two AZs."
  type        = list(string)

  validation {
    condition     = length(var.public_subnet_ids) >= 2
    error_message = "The ALB needs at least two public subnets in different AZs."
  }
}

variable "private_subnet_ids" {
  description = "Private subnet IDs where Fargate tasks will run. Provide at least two AZs."
  type        = list(string)

  validation {
    condition     = length(var.private_subnet_ids) >= 2
    error_message = "Fargate service needs at least two private subnets for HA."
  }
}

variable "container_image" {
  description = "Container image to deploy (e.g. 'nginx:1.27' or an ECR URI with tag)."
  type        = string
}

variable "container_port" {
  description = "TCP port the container listens on."
  type        = number
  default     = 80
}

variable "cpu" {
  description = "Fargate task CPU units. Valid Fargate combinations apply (256, 512, 1024, ...)."
  type        = number
  default     = 256
}

variable "memory" {
  description = "Fargate task memory (MiB). Must be a valid combination with cpu."
  type        = number
  default     = 512
}

variable "desired_count" {
  description = "Number of task replicas the service should maintain."
  type        = number
  default     = 2
}

variable "health_check_path" {
  description = "HTTP path the ALB target group uses to health-check tasks."
  type        = string
  default     = "/"
}

variable "log_retention_days" {
  description = "CloudWatch log retention for the task's log group."
  type        = number
  default     = 30
}

variable "tags" {
  description = "Tags applied to every resource."
  type        = map(string)
  default     = {}
}
