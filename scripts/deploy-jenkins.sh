#!/bin/bash

# Jenkins ECS Deployment Configuration
# This script creates Jenkins infrastructure in AWS ECS

echo "Creating Jenkins ECS Deployment..."

# Variables
JENKINS_TASK_DEFINITION="springboot-mongodb-crud-jenkins-task"
JENKINS_SERVICE="springboot-mongodb-crud-jenkins-service"
JENKINS_CONTAINER_NAME="jenkins"
JENKINS_PORT=8080
JENKINS_AGENT_PORT=50000

echo "Configuration:"
echo "  Task Definition: $JENKINS_TASK_DEFINITION"
echo "  Service: $JENKINS_SERVICE"
echo "  Container: $JENKINS_CONTAINER_NAME"
echo "  Port: $JENKINS_PORT"
echo "  Agent Port: $JENKINS_AGENT_PORT"

echo ""
echo "Next: Add the jenkins.tf configuration to your Terraform"
