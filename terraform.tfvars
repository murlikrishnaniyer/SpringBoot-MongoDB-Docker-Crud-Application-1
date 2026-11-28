# Terraform variables for Spring Boot MongoDB AWS ECS Deployment
# Copy this file to terraform.tfvars and customize for your environment

# AWS Region
aws_region = "ap-south-2"

# Environment identifier
environment = "dev"

# Application Settings
app_name           = "springboot-mongodb-crud"
docker_image_url   = "docker.io/tekpie/springboot-mongodb-docker-crud-application-app"
docker_image_tag   = "latest"

# Spring Boot Task Configuration (CPU in units: 256, 512, 1024, 2048, 4096)
spring_cpu           = 512
spring_memory        = 1024
spring_desired_count = 2

# MongoDB Task Configuration
mongo_cpu           = 256
mongo_memory        = 512
mongo_desired_count = 1

# Logging
log_retention_days = 7

# Auto-scaling Settings
enable_autoscaling         = false
autoscaling_min_capacity   = 1
autoscaling_max_capacity   = 4

# Tags applied to all resources
tags = {
  Project     = "SpringBoot-MongoDB-CRUD"
  ManagedBy   = "Terraform"
  Environment = "Development"
  Owner       = "DevOps Team"
  CostCenter  = "Engineering"
}
