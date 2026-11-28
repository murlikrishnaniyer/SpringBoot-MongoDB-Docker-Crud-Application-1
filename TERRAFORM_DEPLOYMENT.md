# Terraform AWS ECS Deployment Guide

## Overview

This Terraform configuration deploys a Spring Boot MongoDB CRUD application to AWS ECS (Fargate) with:
- Application Load Balancer (ALB)
- Auto-scaling capability
- CloudWatch monitoring
- Service-to-service communication via Service Connect
- HA setup across 2 availability zones

---

## Prerequisites

### Local Setup
1. **AWS CLI** installed and configured
   ```bash
   aws configure
   # Enter: AWS Access Key ID, Secret Key, Region (ap-south-2), Output (json)
   ```

2. **Terraform** v1.0+ installed
   ```bash
   terraform --version
   ```

3. **Docker credentials** pushed to Docker Hub
   ```bash
   docker build -t your-docker-username/springboot-mongodb-docker-crud-application-app .
   docker push your-docker-username/springboot-mongodb-docker-crud-application-app
   ```

4. **AWS Account** with appropriate permissions
   - EC2, ECS, ALB, IAM, CloudWatch, CloudFormation

---

## Pre-Deployment Checklist

- [ ] Docker image built and pushed to Docker Hub
- [ ] AWS credentials configured locally (`aws configure`)
- [ ] AWS region exists and has capacity (ap-south-2)
- [ ] Terraform state backend configured (optional but recommended)
- [ ] terraform.tfvars file created with correct Docker image name
- [ ] Jenkins image URL updated if using custom registry
- [ ] Application has Spring Boot Actuator enabled

---

## Step 1: Prepare Terraform Configuration

### Option A: Quick Start (Local State)

```bash
cd D:\MyGitHub\SpringBoot-MongoDB-Docker-Crud-Application

# Create tfvars file from template
cp terraform.tfvars.example terraform.tfvars

# Edit terraform.tfvars with your values
# Update: docker_image_url to your Docker Hub repo
```

### Option B: Production Setup (S3 Backend)

Create S3 bucket and DynamoDB table for state locking:

```bash
# Create S3 bucket
aws s3 mb s3://springboot-mongodb-crud-terraform-state --region ap-south-2

# Enable versioning
aws s3api put-bucket-versioning \
  --bucket springboot-mongodb-crud-terraform-state \
  --versioning-configuration Status=Enabled

# Create DynamoDB table
aws dynamodb create-table \
  --table-name terraform-locks \
  --attribute-definitions AttributeName=LockID,AttributeType=S \
  --key-schema AttributeName=LockID,KeyType=HASH \
  --billing-mode PAY_PER_REQUEST \
  --region ap-south-2

# Uncomment backend block in main.tf
```

---

## Step 2: Initialize Terraform

```bash
terraform init
```

Expected output:
```
Terraform has been successfully configured!
```

---

## Step 3: Validate Configuration

```bash
terraform validate
```

Expected output:
```
Success! The configuration is valid.
```

---

## Step 4: Plan Deployment

```bash
terraform plan -out=tfplan
```

Review the output to verify:
- [ ] VPC and subnets created
- [ ] ECS cluster created
- [ ] MongoDB service defined
- [ ] Spring Boot service defined
- [ ] ALB and target groups created
- [ ] Security groups configured correctly
- [ ] IAM roles created

**Save the plan file** (tfplan) for consistent deployment.

---

## Step 5: Apply Configuration

```bash
terraform apply tfplan
```

This will create:
1. VPC with 2 public subnets across 2 AZs
2. Internet Gateway and route tables
3. Security groups for ALB, Spring App, MongoDB
4. ECS Cluster with Fargate capacity
5. MongoDB task and service
6. Spring Boot task and service
7. Application Load Balancer
8. CloudWatch log groups

**Expected duration**: 3-5 minutes

---

## Step 6: Access Application

After deployment completes, retrieve the ALB URL:

```bash
# View all outputs
terraform output

# Get just the ALB URL
terraform output -raw alb_url

# Example output
# http://spring-app-alb-123456789.ap-south-2.elb.amazonaws.com
```

### Test the Application

```bash
# Get health status
curl http://your-alb-dns-name/actuator/health

# List books (example)
curl http://your-alb-dns-name/api/books

# Add a book (example - adjust JSON as needed)
curl -X POST http://your-alb-dns-name/api/books \
  -H "Content-Type: application/json" \
  -d '{"title":"Spring in Action","author":"Craig Walls"}'
```

---

## Step 7: Monitor Deployment

### View Logs

```bash
# Stream Spring app logs in real-time
aws logs tail /ecs/spring-app --follow --region ap-south-2

# Stream MongoDB logs
aws logs tail /ecs/mongo --follow --region ap-south-2

# View last 100 log events
aws logs tail /ecs/spring-app --max-items 100
```

### Check Service Status

```bash
# Get Spring service status
aws ecs describe-services \
  --cluster springboot-mongodb-crud-cluster \
  --services springboot-mongodb-crud-spring-service \
  --region ap-south-2

# Get task status
aws ecs list-tasks \
  --cluster springboot-mongodb-crud-cluster \
  --region ap-south-2

# Describe specific task
aws ecs describe-tasks \
  --cluster springboot-mongodb-crud-cluster \
  --tasks <task-arn> \
  --region ap-south-2
```

### CloudWatch Metrics

1. Go to AWS Console → CloudWatch → Dashboards
2. Select ECS metrics to monitor:
   - Task Count (Desired vs Running)
   - CPU/Memory utilization
   - ALB target health
   - HTTP request count

---

## Updating the Application

### Deploy New Docker Image

```bash
# 1. Build and push new image
docker build -t your-docker-username/springboot-mongodb-docker-crud-application-app:v2 .
docker push your-docker-username/springboot-mongodb-docker-crud-application-app:v2

# 2. Update terraform.tfvars
# Change: docker_image_tag = "v2"

# 3. Apply changes
terraform plan
terraform apply

# 4. Force immediate update (optional)
aws ecs update-service \
  --cluster springboot-mongodb-crud-cluster \
  --service springboot-mongodb-crud-spring-service \
  --force-new-deployment \
  --region ap-south-2
```

### Update Environment Variables

```bash
# Edit main.tf environment section
# Example: Add new SPRING_DATA_MONGODB_DATABASE

# 1. Replan and review changes
terraform plan

# 2. Apply
terraform apply

# 3. Containers will redeploy with new variables
```

---

## Scaling the Application

### Horizontal Scaling (Add More Containers)

```bash
# Update terraform.tfvars
spring_desired_count = 3  # was 2

# Apply changes
terraform plan
terraform apply
```

### Auto-Scaling Setup

```bash
# Update terraform.tfvars
enable_autoscaling = true
autoscaling_min_capacity = 1
autoscaling_max_capacity = 4

# Apply changes
terraform plan
terraform apply

# Now ECS will automatically scale based on:
# - CPU utilization > 70% → scale up
# - Memory utilization > 80% → scale up
```

### Vertical Scaling (Larger Instances)

```bash
# Update terraform.tfvars
spring_cpu = 1024   # was 512
spring_memory = 2048  # was 1024

# Apply changes
terraform plan
terraform apply
```

---

## Troubleshooting

### ALB Health Check Failing

**Problem**: Target group shows unhealthy targets

```bash
# 1. Check Spring app is running
aws logs tail /ecs/spring-app --follow

# 2. Verify health endpoint exists
curl http://your-alb-dns-name/actuator/health

# 3. Ensure application.properties includes
# management.endpoints.web.exposure.include=health

# 4. Check security group rules
aws ec2 describe-security-groups \
  --region ap-south-2 --query 'SecurityGroups[?GroupName==`springboot-mongodb-crud-spring-sg`]'

# 5. Force new deployment
aws ecs update-service \
  --cluster springboot-mongodb-crud-cluster \
  --service springboot-mongodb-crud-spring-service \
  --force-new-deployment \
  --region ap-south-2
```

### MongoDB Connection Error

**Problem**: Spring app can't connect to MongoDB

```bash
# 1. Check MongoDB service is running
aws ecs describe-services \
  --cluster springboot-mongodb-crud-cluster \
  --services springboot-mongodb-crud-mongo-service \
  --region ap-south-2

# 2. View MongoDB logs
aws logs tail /ecs/mongo --follow

# 3. Verify Service Connect DNS resolution
# MongoDB should be at: mongo.springboot-mongodb-crud.local:27017

# 4. Check security group allows connection
aws ec2 describe-security-groups \
  --region ap-south-2 --query 'SecurityGroups[?GroupName==`springboot-mongodb-crud-mongo-sg`]'

# 5. Restart services
aws ecs update-service \
  --cluster springboot-mongodb-crud-cluster \
  --service springboot-mongodb-crud-mongo-service \
  --force-new-deployment \
  --region ap-south-2
```

### Tasks Stuck in PENDING

**Problem**: Tasks not transitioning to RUNNING

```bash
# 1. Check logs
aws logs tail /ecs/spring-app --follow

# 2. Get detailed task info
aws ecs describe-tasks \
  --cluster springboot-mongodb-crud-cluster \
  --tasks <task-arn> \
  --region ap-south-2

# 3. Common causes:
# - Docker image not found/not accessible
# - Insufficient cluster capacity
# - Security group blocking traffic
# - Environment variables incorrect

# 4. Try stopping and redeploying
aws ecs update-service \
  --cluster springboot-mongodb-crud-cluster \
  --service springboot-mongodb-crud-spring-service \
  --desired-count 0 \
  --region ap-south-2

# Wait 30 seconds
aws ecs update-service \
  --cluster springboot-mongodb-crud-cluster \
  --service springboot-mongodb-crud-spring-service \
  --desired-count 2 \
  --region ap-south-2
```

---

## Cost Optimization

### Use Spot Instances

```bash
# Already configured in capacity providers
# Reduces cost by up to 70% but less stable

# To enable Spot:
# Update cluster to prefer FARGATE_SPOT
```

### Auto-Scaling (Scale Down)

```bash
# Reduce underutilized instances
terraform apply -var="spring_desired_count=1"
```

### CloudWatch Logs Retention

```bash
# Current: 7 days
# To reduce costs: terraform apply -var="log_retention_days=3"
```

---

## Destroying Infrastructure

```bash
# Plan destruction
terraform plan -destroy

# Destroy all resources (WARNING: Non-reversible!)
terraform destroy

# Force destroy without confirmation
terraform destroy -auto-approve
```

This will remove:
- ECS services and tasks
- ALB and target groups
- VPC, subnets, IGW
- Security groups
- IAM roles
- CloudWatch log groups

---

## Integration with Jenkins Pipeline

The Jenkinsfile already includes a stage to update ECS:

```groovy
stage('Deploy - Docker Compose') {
    steps {
        sh '''
            docker-compose down || true
            docker-compose up --pull always -d
        '''
    }
}
```

To integrate with Terraform ECS deployment:

```groovy
stage('Deploy - Terraform') {
    steps {
        sh '''
            cd terraform
            terraform init
            terraform plan -out=tfplan
            terraform apply tfplan
        '''
    }
}
```

---

## Production Recommendations

1. **State Management**
   - Use S3 backend with versioning
   - Enable state locking with DynamoDB
   - Encrypt state file

2. **Security**
   - Add HTTPS listener to ALB
   - Use AWS Secrets Manager for sensitive data
   - Implement WAF rules on ALB
   - Use private subnets for MongoDB

3. **High Availability**
   - Increase desired_count to 3+
   - Use auto-scaling policies
   - Configure multi-region backup

4. **Monitoring**
   - Enable ECS Container Insights
   - Set up CloudWatch alarms
   - Configure SNS notifications
   - Integrate with PagerDuty/OpsGenie

5. **Logging**
   - Increase log retention as needed
   - Integrate with Splunk/Datadog
   - Set up log-based metrics

6. **Backup**
   - Enable MongoDB backups
   - Use AWS Backup service
   - Test restore procedures regularly

---

## Additional Resources

- [Terraform AWS Provider](https://registry.terraform.io/providers/hashicorp/aws/latest/docs)
- [ECS Best Practices](https://docs.aws.amazon.com/AmazonECS/latest/developerguide/ecs-best-practices.html)
- [Fargate Pricing](https://aws.amazon.com/fargate/pricing/)
- [Spring Boot on AWS](https://docs.aws.amazon.com/prescriptive-guidance/latest/migration-java-application/welcome.html)

---

## Support & Issues

For issues:
1. Check CloudWatch logs: `aws logs tail /ecs/spring-app --follow`
2. Review terraform output: `terraform output`
3. Verify AWS credentials: `aws sts get-caller-identity`
4. Check security group rules in AWS Console
5. Review application configuration in Spring app logs
