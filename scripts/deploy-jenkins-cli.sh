#!/bin/bash

# Quick Jenkins Deployment via AWS CLI (bypassing Terraform issues)

CLUSTER="springboot-mongodb-crud-cluster"
REGION="ap-south-2"
TASK_FAMILY="jenkins-simple"
SERVICE_NAME="jenkins-simple-service"
IMAGE="jenkins/jenkins:lts-jdk21"
CPU="1024"
MEMORY="2048"
CONTAINER_PORT="8080"
EXECUTION_ROLE_ARN="arn:aws:iam::914223434076:role/springboot-mongodb-crud-ecs-task-execution-role"
ALB_ARN="arn:aws:elasticloadbalancing:ap-south-2:914223434076:loadbalancer/app/sbt-crud-alb/b8cd292385f3533e"
SUBNET="subnet-0212477a45958dd1f"
SECURITY_GROUP="sg-0d60c87ff8cd114f0"

echo "Creating Jenkins Task Definition..."

# Register task definition
aws ecs register-task-definition \
  --family $TASK_FAMILY \
  --network-mode awsvpc \
  --requires-compatibilities FARGATE \
  --cpu $CPU \
  --memory $MEMORY \
  --execution-role-arn $EXECUTION_ROLE_ARN \
  --container-definitions "[
    {
      \"name\": \"jenkins\",
      \"image\": \"$IMAGE\",
      \"essential\": true,
      \"portMappings\": [
        {
          \"name\": \"jenkins-ui\",
          \"containerPort\": $CONTAINER_PORT,
          \"hostPort\": $CONTAINER_PORT,
          \"protocol\": \"tcp\"
        }
      ],
      \"environment\": [
        {
          \"name\": \"JENKINS_OPTS\",
          \"value\": \"-Djenkins.install.runSetupWizard=false\"
        },
        {
          \"name\": \"JAVA_OPTS\",
          \"value\": \"-Xmx1500m -Xms1500m\"
        }
      ],
      \"logConfiguration\": {
        \"logDriver\": \"awslogs\",
        \"options\": {
          \"awslogs-group\": \"/ecs/jenkins-simple\",
          \"awslogs-region\": \"$REGION\",
          \"awslogs-stream-prefix\": \"jenkins\"
        }
      }
    }
  ]" \
  --region $REGION

echo "Creating ECS Service..."

# Create service
aws ecs create-service \
  --cluster $CLUSTER \
  --service-name $SERVICE_NAME \
  --task-definition $TASK_FAMILY \
  --desired-count 1 \
  --launch-type FARGATE \
  --network-configuration "awsvpcConfiguration={subnets=[$SUBNET],securityGroups=[$SECURITY_GROUP],assignPublicIp=ENABLED}" \
  --load-balancers "targetGroupArn=arn:aws:elasticloadbalancing:ap-south-2:914223434076:targetgroup/jenkins-simple-tg/target-group-id,containerName=jenkins,containerPort=$CONTAINER_PORT" \
  --region $REGION

echo "✅ Jenkins service creation initiated!"
echo "Monitor status with:"
echo "aws ecs describe-services --cluster $CLUSTER --services $SERVICE_NAME --region $REGION"
