# ==============================================================================
# JENKINS IN AWS ECS FARGATE - SIMPLIFIED (Without EFS complexity)
# ==============================================================================

# ==============================================================================
# JENKINS SECURITY GROUP
# ==============================================================================

resource "aws_security_group" "jenkins_sg_simple" {
  name        = "${var.app_name}-jenkins-simple-sg"
  description = "Security group for Jenkins"
  vpc_id      = aws_vpc.main.id

  # Jenkins UI (8080)
  ingress {
    from_port       = 8080
    to_port         = 8080
    protocol        = "tcp"
    security_groups = [aws_security_group.alb_sg.id]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "${var.app_name}-jenkins-simple-sg"
  }
}

# ==============================================================================
# JENKINS CLOUDWATCH LOGS
# ==============================================================================

resource "aws_cloudwatch_log_group" "jenkins_logs_simple" {
  name              = "/ecs/jenkins-simple"
  retention_in_days = var.log_retention_days

  tags = {
    Name = "${var.app_name}-jenkins-simple-logs"
  }
}

# ==============================================================================
# JENKINS ECS TASK DEFINITION (Simplified - No EFS)
# ==============================================================================

resource "aws_ecs_task_definition" "jenkins_simple" {
  family                   = "${var.app_name}-jenkins-simple-task"
  network_mode             = "awsvpc"
  requires_compatibilities = ["FARGATE"]
  cpu                      = "1024"
  memory                   = "2048"
  execution_role_arn       = aws_iam_role.ecs_execution_role.arn

  container_definitions = jsonencode([{
    name      = "jenkins"
    image     = "jenkins/jenkins:lts-jdk21"
    essential = true
    
    portMappings = [{
      name          = "jenkins-ui"
      containerPort = 8080
      hostPort      = 8080
      protocol      = "tcp"
    }]

    environment = [
      {
        name  = "JENKINS_OPTS"
        value = "-Djenkins.install.runSetupWizard=false"
      },
      {
        name  = "JAVA_OPTS"
        value = "-Xmx1500m -Xms1500m"
      }
    ]

    logConfiguration = {
      logDriver = "awslogs"
      options = {
        "awslogs-group"         = aws_cloudwatch_log_group.jenkins_logs_simple.name
        "awslogs-region"        = var.aws_region
        "awslogs-stream-prefix" = "jenkins"
      }
    }
  }])

  tags = {
    Name = "${var.app_name}-jenkins-simple-task"
  }
}

# ==============================================================================
# JENKINS ALB TARGET GROUP & LISTENER
# ==============================================================================

resource "aws_lb_target_group" "jenkins_tg_simple" {
  name        = "jenkins-simple-tg"
  port        = 8080
  protocol    = "HTTP"
  vpc_id      = aws_vpc.main.id
  target_type = "ip"

  health_check {
    healthy_threshold   = 2
    unhealthy_threshold = 3
    timeout             = 10
    interval            = 30
    path                = "/"
    matcher             = "200,403"
  }

  deregistration_delay = 30

  tags = {
    Name = "jenkins-simple-tg"
  }
}

# ALB Listener for Jenkins (port 8888)
resource "aws_lb_listener" "jenkins_simple" {
  load_balancer_arn = aws_lb.app_alb.arn
  port              = "8888"
  protocol          = "HTTP"

  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.jenkins_tg_simple.arn
  }
}

# ==============================================================================
# JENKINS ECS SERVICE (Simplified)
# ==============================================================================

resource "aws_ecs_service" "jenkins_simple" {
  name            = "${var.app_name}-jenkins-simple-service"
  cluster         = aws_ecs_cluster.main.id
  task_definition = aws_ecs_task_definition.jenkins_simple.arn
  desired_count   = 1
  launch_type     = "FARGATE"

  network_configuration {
    subnets          = [aws_subnet.public_1.id]
    security_groups  = [aws_security_group.jenkins_sg_simple.id]
    assign_public_ip = true
  }

  load_balancer {
    target_group_arn = aws_lb_target_group.jenkins_tg_simple.arn
    container_name   = "jenkins"
    container_port   = 8080
  }

  tags = {
    Name = "${var.app_name}-jenkins-simple-service"
  }

  depends_on = [
    aws_lb_listener.jenkins_simple,
    aws_iam_role_policy.ecs_cw_policy
  ]
}

# ==============================================================================
# OUTPUTS
# ==============================================================================

output "jenkins_url_simple" {
  value       = "http://${aws_lb.app_alb.dns_name}:8888"
  description = "Jenkins URL (Simplified)"
}

output "jenkins_service_simple" {
  value       = aws_ecs_service.jenkins_simple.name
  description = "Jenkins ECS service name"
}
