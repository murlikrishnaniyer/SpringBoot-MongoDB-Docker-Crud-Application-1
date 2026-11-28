variable "aws_region" {
  description = "AWS region"
  type        = string
  default     = "ap-south-2"
}

variable "environment" {
  description = "Environment name (dev, staging, prod)"
  type        = string
  default     = "dev"
}

variable "vpc_cidr" {
  description = "CIDR block for VPC"
  type        = string
  default     = "10.0.0.0/16"
}

variable "app_name" {
  description = "Application name"
  type        = string
  default     = "springboot-mongodb-crud"
}

variable "docker_image_url" {
  description = "Docker image URL for Spring Boot app"
  type        = string
  default     = "docker.io/tekpie/springboot-mongodb-docker-crud-application-app"
}

variable "docker_image_tag" {
  description = "Docker image tag"
  type        = string
  default     = "latest"
}

variable "spring_cpu" {
  description = "CPU units for Spring Boot task (256, 512, 1024, 2048, 4096)"
  type        = number
  default     = 512
}

variable "spring_memory" {
  description = "Memory in MB for Spring Boot task"
  type        = number
  default     = 1024
}

variable "mongo_cpu" {
  description = "CPU units for MongoDB task"
  type        = number
  default     = 256
}

variable "mongo_memory" {
  description = "Memory in MB for MongoDB task"
  type        = number
  default     = 512
}

variable "spring_desired_count" {
  description = "Desired number of Spring Boot tasks"
  type        = number
  default     = 2
}

variable "mongo_desired_count" {
  description = "Desired number of MongoDB tasks"
  type        = number
  default     = 1
}

variable "log_retention_days" {
  description = "CloudWatch log retention in days"
  type        = number
  default     = 7
}

variable "enable_autoscaling" {
  description = "Enable auto-scaling for Spring Boot service"
  type        = bool
  default     = false
}

variable "autoscaling_min_capacity" {
  description = "Minimum number of tasks for autoscaling"
  type        = number
  default     = 1
}

variable "autoscaling_max_capacity" {
  description = "Maximum number of tasks for autoscaling"
  type        = number
  default     = 4
}

variable "tags" {
  description = "Common tags for all resources"
  type        = map(string)
  default = {
    Project     = "SpringBoot-MongoDB-CRUD"
    ManagedBy   = "Terraform"
    Environment = "Development"
  }
}
