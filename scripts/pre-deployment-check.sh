#!/bin/bash

# Pre-deployment validation script for Terraform AWS ECS deployment
# This script checks all prerequisites before running terraform

set -e

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

echo -e "${BLUE}================================================${NC}"
echo -e "${BLUE}Terraform AWS ECS Deployment Validator${NC}"
echo -e "${BLUE}================================================${NC}"
echo ""

CHECKS_PASSED=0
CHECKS_FAILED=0

# Function to print check result
print_check() {
    if [ $1 -eq 0 ]; then
        echo -e "${GREEN}✓${NC} $2"
        ((CHECKS_PASSED++))
    else
        echo -e "${RED}✗${NC} $2"
        ((CHECKS_FAILED++))
    fi
}

# ===================== LOCAL TOOLS =====================
echo -e "${YELLOW}Checking Local Tools...${NC}"
echo ""

# Check Terraform
if command -v terraform &> /dev/null; then
    TERRAFORM_VERSION=$(terraform --version | head -n1)
    print_check 0 "Terraform installed: $TERRAFORM_VERSION"
else
    print_check 1 "Terraform not found. Install from: https://www.terraform.io/downloads"
fi

# Check AWS CLI
if command -v aws &> /dev/null; then
    AWS_VERSION=$(aws --version)
    print_check 0 "AWS CLI installed: $AWS_VERSION"
else
    print_check 1 "AWS CLI not found. Install from: https://aws.amazon.com/cli/"
fi

# Check Docker
if command -v docker &> /dev/null; then
    DOCKER_VERSION=$(docker --version)
    print_check 0 "Docker installed: $DOCKER_VERSION"
else
    print_check 1 "Docker not found. Install from: https://www.docker.com/"
fi

# Check Git
if command -v git &> /dev/null; then
    GIT_VERSION=$(git --version)
    print_check 0 "Git installed: $GIT_VERSION"
else
    print_check 1 "Git not found"
fi

echo ""

# ===================== AWS CONFIGURATION =====================
echo -e "${YELLOW}Checking AWS Configuration...${NC}"
echo ""

# Check AWS credentials
if aws sts get-caller-identity &> /dev/null; then
    AWS_ACCOUNT=$(aws sts get-caller-identity --query Account --output text)
    AWS_REGION=$(aws configure get region)
    print_check 0 "AWS credentials configured (Account: $AWS_ACCOUNT, Region: $AWS_REGION)"
else
    print_check 1 "AWS credentials not configured. Run: aws configure"
fi

# Check AWS region
if [ ! -z "$AWS_REGION" ]; then
    print_check 0 "AWS region set: $AWS_REGION"
else
    print_check 1 "AWS region not set. Run: aws configure"
fi

# Verify specified region exists
if aws ec2 describe-regions --region-names ap-south-2 &> /dev/null; then
    print_check 0 "Region ap-south-2 is available"
else
    print_check 1 "Region ap-south-2 not available"
fi

echo ""

# ===================== TERRAFORM FILES =====================
echo -e "${YELLOW}Checking Terraform Files...${NC}"
echo ""

# Check main.tf
if [ -f "main.tf" ]; then
    print_check 0 "main.tf exists"
else
    print_check 1 "main.tf not found"
fi

# Check variables.tf
if [ -f "variables.tf" ]; then
    print_check 0 "variables.tf exists"
else
    print_check 1 "variables.tf not found"
fi

# Check outputs.tf
if [ -f "outputs.tf" ]; then
    print_check 0 "outputs.tf exists"
else
    print_check 1 "outputs.tf not found"
fi

# Check terraform.tfvars
if [ -f "terraform.tfvars" ]; then
    print_check 0 "terraform.tfvars exists"
else
    print_check 1 "terraform.tfvars not found. Copy from terraform.tfvars.example: cp terraform.tfvars.example terraform.tfvars"
fi

# Check .terraform directory (initialized)
if [ -d ".terraform" ]; then
    print_check 0 "Terraform initialized (.terraform directory exists)"
else
    print_check 1 "Terraform not initialized. Run: terraform init"
fi

echo ""

# ===================== APPLICATION FILES =====================
echo -e "${YELLOW}Checking Application Files...${NC}"
echo ""

# Check Dockerfile
if [ -f "Dockerfile" ]; then
    print_check 0 "Dockerfile exists"
else
    print_check 1 "Dockerfile not found"
fi

# Check pom.xml
if [ -f "pom.xml" ]; then
    print_check 0 "pom.xml exists"
else
    print_check 1 "pom.xml not found"
fi

# Check docker-compose.yml
if [ -f "docker-compose.yml" ]; then
    print_check 0 "docker-compose.yml exists"
else
    print_check 1 "docker-compose.yml not found"
fi

echo ""

# ===================== DOCKER IMAGE =====================
echo -e "${YELLOW}Checking Docker Image...${NC}"
echo ""

# Extract docker image URL from terraform.tfvars
if [ -f "terraform.tfvars" ]; then
    DOCKER_IMAGE=$(grep "docker_image_url" terraform.tfvars | cut -d'"' -f2)
    DOCKER_TAG=$(grep "docker_image_tag" terraform.tfvars | cut -d'"' -f2)
    
    if [ ! -z "$DOCKER_IMAGE" ]; then
        echo "Docker Image: $DOCKER_IMAGE:$DOCKER_TAG"
        echo ""
        
        # Check if image exists in Docker Hub
        if docker pull "$DOCKER_IMAGE:$DOCKER_TAG" &> /dev/null; then
            print_check 0 "Docker image exists and is accessible: $DOCKER_IMAGE:$DOCKER_TAG"
        else
            print_check 1 "Docker image not found or not accessible: $DOCKER_IMAGE:$DOCKER_TAG"
            echo -e "${YELLOW}   Hint: Build and push locally:${NC}"
            echo -e "${YELLOW}   docker build -t $DOCKER_IMAGE:$DOCKER_TAG .${NC}"
            echo -e "${YELLOW}   docker push $DOCKER_IMAGE:$DOCKER_TAG${NC}"
        fi
    fi
fi

echo ""

# ===================== TERRAFORM VALIDATION =====================
echo -e "${YELLOW}Running Terraform Validation...${NC}"
echo ""

if terraform validate &> /tmp/terraform_validate.log; then
    print_check 0 "Terraform configuration is valid"
else
    print_check 1 "Terraform configuration has errors:"
    cat /tmp/terraform_validate.log
fi

echo ""

# ===================== SUMMARY =====================
echo -e "${BLUE}================================================${NC}"
echo -e "${BLUE}Validation Summary${NC}"
echo -e "${BLUE}================================================${NC}"
echo ""

TOTAL_CHECKS=$((CHECKS_PASSED + CHECKS_FAILED))
echo "Total Checks: $TOTAL_CHECKS"
echo -e "Passed: ${GREEN}$CHECKS_PASSED${NC}"
echo -e "Failed: ${RED}$CHECKS_FAILED${NC}"
echo ""

if [ $CHECKS_FAILED -eq 0 ]; then
    echo -e "${GREEN}✓ All checks passed! Ready to deploy.${NC}"
    echo ""
    echo -e "${BLUE}Next steps:${NC}"
    echo "  1. Review terraform plan: terraform plan"
    echo "  2. Deploy: terraform apply"
    echo "  3. Monitor: aws logs tail /ecs/spring-app --follow"
    echo ""
    exit 0
else
    echo -e "${RED}✗ $CHECKS_FAILED check(s) failed. Please fix and try again.${NC}"
    echo ""
    exit 1
fi
