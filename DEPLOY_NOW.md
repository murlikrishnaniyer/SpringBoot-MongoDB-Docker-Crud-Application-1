# 🚀 TERRAFORM QUICK START - DEPLOY IN 2 COMMANDS

## Current Status: ✅ READY TO DEPLOY

Your plan file is created and ready. The application infrastructure is 2 commands away from running in AWS.

---

## Deploy Now (2 Commands)

### Command 1: Verify Plan
```bash
terraform show tfplan
```

This will show you exactly what will be created. Review and confirm it looks correct.

### Command 2: Deploy
```bash
terraform apply tfplan
```

**That's it!** Wait 3-5 minutes for resources to create.

---

## After Deployment (Get Your URL)

```bash
terraform output -raw alb_url
```

**Copy the URL and test it:**
```bash
curl http://<PASTE-URL-HERE>/actuator/health
```

Expected response:
```json
{"status":"UP"}
```

---

## 📊 What Gets Created

```
✓ AWS VPC with 2 subnets (Multi-AZ)
✓ Spring Boot App (2 tasks, auto-scaling ready)
✓ MongoDB (1 task)
✓ Application Load Balancer
✓ Security Groups (restrictive)
✓ CloudWatch Logs
✓ Service Discovery (for internal communication)
```

**Total Resources**: ~18-20
**Estimated Cost**: $50-80/month
**Deployment Time**: 3-5 minutes

---

## 🎯 Quick Reference

| Task | Command |
|------|---------|
| Show plan | `terraform show tfplan` |
| Deploy | `terraform apply tfplan` |
| Get URL | `terraform output -raw alb_url` |
| View logs | `aws logs tail /ecs/spring-app --follow` |
| Check status | `terraform output` |
| Destroy | `terraform destroy -auto-approve` |
| Scale up | `Edit terraform.tfvars, then terraform apply` |

---

## ✅ Checklist Before Deploying

- [ ] Docker image is publicly available (or update terraform.tfvars)
- [ ] AWS credentials are set up
- [ ] You've reviewed `terraform show tfplan` output
- [ ] You understand the ~$50-80/month cost

---

## 🚨 If Anything Goes Wrong

### Immediate Cleanup
```bash
terraform destroy -auto-approve
```

This removes all AWS resources and stops charges.

### View Error Logs
```bash
aws logs tail /ecs/spring-app --follow --region ap-south-2
```

### Check Service Status
```bash
aws ecs describe-services \
  --cluster springboot-mongodb-crud-cluster \
  --services springboot-mongodb-crud-spring-service \
  --region ap-south-2
```

---

## 📚 Full Documentation

- **AWS_DEPLOYMENT_QUICKSTART.md** - Complete 5-minute guide
- **TERRAFORM_DEPLOYMENT.md** - Comprehensive guide
- **TERRAFORM_PLAN_SUCCESS.md** - Plan details

---

## Ready? Let's Go! 🎉

```bash
# Deploy
terraform apply tfplan

# Wait 5 minutes...

# Get URL
terraform output -raw alb_url

# Test
curl http://<URL>/actuator/health
```

**You're done!** Your application is now running in AWS ECS.

---

**Need to update?** Edit `terraform.tfvars` then run `terraform apply` again.

**Need to stop?** Run `terraform destroy -auto-approve`.
