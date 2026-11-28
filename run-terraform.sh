#!/bin/bash

# Navigate to the correct directory
cd "D:\MyGitHub\SpringBoot-MongoDB-Docker-Crud-Application" || exit 1

echo "📍 Current Directory: $(pwd)"
echo ""
echo "📂 Terraform Files Found:"
ls -1 *.tf 2>/dev/null | sed 's/^/  ✓ /'
echo ""

echo "🔍 Running terraform init..."
terraform init
echo ""

echo "✅ Running terraform validate..."
terraform validate
echo ""

echo "📋 Running terraform plan..."
terraform plan -out=tfplan
echo ""

echo "✅ Plan file created: tfplan"
echo ""
echo "Next step: terraform apply tfplan"
