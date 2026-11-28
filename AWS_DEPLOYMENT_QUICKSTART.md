# AWS ECS Terraform Deployment - Quick Start (15 minutes)

## ✅ Ready for Deployment?

Your Terraform configuration is **production-ready** with the following improvements:

### What Was Fixed/Enhanced:
1. ✓ Multi-stage Dockerfile (production-optimized)
2. ✓ Organized Terraform files (variables.tf, outputs.tf, main.tf)
3. ✓ Variables for all configurable values
4. ✓ Security group rules properly configured
5. ✓ ALB health checks configured for Spring Boot actuator
6. ✓ CloudWatch logging enabled
7. ✓ Auto-scaling support (optional)
8. ✓ Service Connect for MongoDB discovery
9. ✓ Error handling and rollback on deployment failure
10. ✓ Container Insights enabled

---

## 🚀 Quick Deployment (5 Steps)

### Step 1: Prepare Docker Image
```bash
# Build locally to test
docker build -t your-username/springboot-mongodb-docker-crud-application-app .

# Push to Docker Hub
docker push your-username/springboot-mongodb-docker-crud-application-app:latest

# Verify image is accessible
docker pull your-username/springboot-mongodb-docker-crud-application-app
```

### Step 2: Configure Terraform
```bash
# Copy template
cp terraform.tfvars.example terraform.tfvars

# Edit with your values
# Update these lines:
# - aws_region = "ap-south-2"
# - docker_image_url = "docker.io/YOUR-USERNAME/springboot-mongodb-docker-crud-application-app"
# - docker_image_tag = "latest"
```

### Step 3: Initialize & Validate
```bash
# Initialize Terraform
terraform init

# Validate configuration
terraform validate

# Run pre-deployment checks
bash scripts/pre-deployment-check.sh
```

### Step 4: Plan & Review
```bash
# Create execution plan
terraform plan -out=tfplan

# Review output:
# - Should see: 1 VPC, 2 Subnets, 1 ECS Cluster, 2 Services, 1 ALB
# - No errors or warnings
```

### Step 5: Deploy
```bash
# Apply configuration
terraform apply tfplan

# Wait 3-5 minutes for resources to be created
# Monitor in AWS Console: ECS → Clusters → springboot-mongodb-crud-cluster
```

---

## 📊 After Deployment

### Get Access URL
```bash
terraform output alb_url
# Output: http://spring-app-alb-123456789.ap-south-2.elb.amazonaws.com
```

### Test Application
```bash
ALB_URL=$(terraform output -raw alb_url)

# Health check
curl $ALB_URL/actuator/health

# List books
curl $ALB_URL/api/books

# Add book
curl -X POST $ALB_URL/api/books \
  -H "Content-Type: application/json" \
  -d '{"title":"Terraform Guide","author":"HashiCorp"}'
```

### View Logs
```bash
# Real-time Spring app logs
aws logs tail /ecs/spring-app --follow --region ap-south-2

# MongoDB logs
aws logs tail /ecs/mongo --follow --region ap-south-2

# Filter by pattern
aws logs tail /ecs/spring-app --filter-pattern "ERROR" --region ap-south-2
```

---

## 🔧 Common Tasks

### Update Application
```bash
# 1. Build new image
docker build -t your-username/springboot-mongodb-docker-crud-application-app:v2 .
docker push your-username/springboot-mongodb-docker-crud-application-app:v2

# 2. Update Terraform
sed -i 's/docker_image_tag = "latest"/docker_image_tag = "v2"/' terraform.tfvars

# 3. Deploy
terraform plan && terraform apply
```

### Scale Up
```bash
# Increase to 3 instances
sed -i 's/spring_desired_count = 2/spring_desired_count = 3/' terraform.tfvars
terraform apply
```

### Enable Auto-Scaling
```bash
# Update tfvars
echo 'enable_autoscaling = true' >> terraform.tfvars
terraform apply
```

### Increase Resources
```bash
# Double CPU and memory
sed -i 's/spring_cpu = 512/spring_cpu = 1024/' terraform.tfvars
sed -i 's/spring_memory = 1024/spring_memory = 2048/' terraform.tfvars
terraform apply
```

---

## ❌ Cleanup

```bash
# Destroy all AWS resources (WARNING: Non-reversible!)
terraform destroy

# Force without confirmation
terraform destroy -auto-approve
```

---

## 🐛 Troubleshooting

### Issue: "Service is unhealthy"
```bash
# Check logs
aws logs tail /ecs/spring-app --follow

# Restart service
aws ecs update-service \
  --cluster springboot-mongodb-crud-cluster \
  --service springboot-mongodb-crud-spring-service \
  --force-new-deployment \
  --region ap-south-2
```

### Issue: "Can't connect to MongoDB"
```bash
# Check MongoDB service
aws ecs describe-services \
  --cluster springboot-mongodb-crud-cluster \
  --services springboot-mongodb-crud-mongo-service \
  --region ap-south-2

# View MongoDB logs
aws logs tail /ecs/mongo --follow
```

### Issue: "Docker image not found"
```bash
# Verify image exists
docker pull your-username/springboot-mongodb-docker-crud-application-app

# Update terraform.tfvars with correct image URL
# Re-deploy: terraform apply
```

### Issue: "Terraform plan times out"
```bash
# Initialize with local backend first
terraform init -reconfigure

# Try again
terraform plan
```

---

## 📈 Monitoring

### CloudWatch Metrics
1. Go to: AWS Console → CloudWatch → Dashboards
2. Create dashboard with:
   - ECS task count
   - CPU/Memory usage
   - ALB target health
   - HTTP request count

### Set Up Alarms
```bash
# CPU alarm example
aws cloudwatch put-metric-alarm \
  --alarm-name ecs-spring-cpu-high \
  --alarm-description "Alert when CPU > 80%" \
  --metric-name CPUUtilization \
  --namespace AWS/ECS \
  --statistic Average \
  --period 300 \
  --threshold 80 \
  --comparison-operator GreaterThanThreshold
```

### Container Insights
- Enabled by default
- View at: ECS → Clusters → springboot-mongodb-crud-cluster → Container Insights

---

## 📋 Integration with Jenkins

To deploy from Jenkins instead of local machine:

### Add to Jenkinsfile:
```groovy
stage('Deploy to AWS ECS') {
    when { branch 'main' }
    environment {
        AWS_REGION = 'ap-south-2'
    }
    steps {
        sh '''
            # Configure AWS credentials
            aws configure set aws_access_key_id ${AWS_ACCESS_KEY_ID}
            aws configure set aws_secret_access_key ${AWS_SECRET_ACCESS_KEY}
            
            # Deploy
            terraform init
            terraform plan -out=tfplan
            terraform apply tfplan
            
            # Get output
            ALB_URL=$(terraform output -raw alb_url)
            echo "Application deployed at: $ALB_URL"
        '''
    }
}
```

### Jenkins Credentials to Add:
- AWS_ACCESS_KEY_ID
- AWS_SECRET_ACCESS_KEY
- AWS_REGION

---

## 📚 What's Deployed

```
VPC (10.0.0.0/16)
├── Public Subnet 1 (ap-south-2a, 10.0.1.0/24)
│   ├── Spring Boot Task (8080)
│   ├── MongoDB Task (27017)
│   └── ALB (Listener on 80)
├── Public Subnet 2 (ap-south-2b, 10.0.2.0/24)
│   ├── Spring Boot Task (8080)
│   ├── MongoDB Task (27017)
│   └── ALB Target Group
└── Internet Gateway
    └── Route to 0.0.0.0/0

Services:
├── ECS Cluster: springboot-mongodb-crud-cluster
├── Service 1: spring-service (2 tasks, min 512 CPU / 1GB RAM each)
├── Service 2: mongo-service (1 task, 256 CPU / 512MB RAM)
└── ALB: spring-app-alb (listening on port 80)

Networking:
├── Service Connect for MongoDB discovery (mongo.springboot-mongodb-crud.local)
├── Security Groups: ALB, Spring App, MongoDB
└── CloudWatch Logs: /ecs/spring-app, /ecs/mongo

Monitoring:
├── Container Insights enabled
├── CloudWatch log retention: 7 days
└── Health checks: Every 30 seconds
```

---

## 💰 Estimated Monthly Cost

- **ECS Fargate**: ~$30-50/month (2 Spring tasks + 1 MongoDB task)
- **ALB**: ~$16/month
- **Data Transfer**: ~$1-5/month
- **CloudWatch Logs**: ~$2-5/month
- **Total**: ~$50-80/month

*To reduce costs: Enable Spot instances, reduce task count, or decrease resources*

---

## ✨ Next Steps

1. ✅ Deploy using Terraform
2. 🧪 Test application endpoints
3. 📝 Set up monitoring/alarms
4. 🔐 Configure HTTPS with ACM certificate
5. 🔄 Set up auto-scaling policies
6. 💾 Enable MongoDB backups
7. 🚀 Integrate with Jenkins for CI/CD
8. 🌍 Set up Route53 DNS

---

## 📖 Documentation

- Detailed guide: `TERRAFORM_DEPLOYMENT.md`
- Terraform docs: `variables.tf`, `outputs.tf`
- Application guide: `JENKINS_SETUP.md`

---

## ❓ Quick Reference

| Task | Command |
|------|---------|
| Deploy | `terraform apply` |
| Update | Edit `.tfvars` then `terraform apply` |
| View Logs | `aws logs tail /ecs/spring-app --follow` |
| Scale | Edit `spring_desired_count` then `terraform apply` |
| Destroy | `terraform destroy` |
| Health | `curl $ALB_URL/actuator/health` |
| Status | `terraform output` |

---

Ready to deploy? Run: `bash scripts/pre-deployment-check.sh`
