output "alb_dns_name" {
  value       = aws_lb.app_alb.dns_name
  description = "DNS name of the Application Load Balancer - use this to access your app"
}

output "alb_url" {
  value       = "http://${aws_lb.app_alb.dns_name}:80"
  description = "Full URL to access the Spring Boot application"
}

output "spring_api_health" {
  value       = "http://${aws_lb.app_alb.dns_name}:80/actuator/health"
  description = "Health check endpoint"
}

output "ecs_cluster_name" {
  value       = aws_ecs_cluster.main.name
  description = "ECS cluster name"
}

output "ecs_cluster_arn" {
  value       = aws_ecs_cluster.main.arn
  description = "ECS cluster ARN"
}

output "spring_service_name" {
  value       = aws_ecs_service.spring.name
  description = "Spring Boot ECS service name"
}

output "mongo_service_name" {
  value       = aws_ecs_service.mongo.name
  description = "MongoDB ECS service name"
}

output "cloudwatch_log_group" {
  value       = aws_cloudwatch_log_group.spring_logs.name
  description = "CloudWatch log group name"
}

output "vpc_id" {
  value       = aws_vpc.main.id
  description = "VPC ID"
}

output "public_subnets" {
  value       = [aws_subnet.public_1.id, aws_subnet.public_2.id]
  description = "Public subnet IDs"
}

output "spring_security_group_id" {
  value       = aws_security_group.spring_sg.id
  description = "Security group ID for Spring App"
}

output "mongo_security_group_id" {
  value       = aws_security_group.mongo_sg.id
  description = "Security group ID for MongoDB"
}

output "alb_security_group_id" {
  value       = aws_security_group.alb_sg.id
  description = "Security group ID for ALB"
}

output "deployment_instructions" {
  value = <<-EOT
    ✅ Deployment Complete!
    
    Access your application:
    - URL: http://${aws_lb.app_alb.dns_name}
    - Health Check: http://${aws_lb.app_alb.dns_name}/actuator/health
    
    View logs in CloudWatch:
    - Log Group: /ecs/spring-app
    - Command: aws logs tail /ecs/spring-app --follow --region ${var.aws_region}
    
    Force container refresh:
    - Command: aws ecs update-service --cluster ${aws_ecs_cluster.main.name} --service spring-service --force-new-deployment --region ${var.aws_region}
    
    Destroy resources:
    - Command: terraform destroy -auto-approve
    
  EOT
  description = "Deployment instructions"
}
