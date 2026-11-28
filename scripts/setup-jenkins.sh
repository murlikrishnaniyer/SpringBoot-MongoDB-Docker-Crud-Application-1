#!/bin/bash

# Jenkins Pipeline Setup Script
# This script creates necessary Jenkins configurations for the Spring Boot MongoDB application

set -e

JENKINS_URL="${JENKINS_URL:-http://localhost:8080}"
JENKINS_USER="${JENKINS_USER:-admin}"
JENKINS_TOKEN="${JENKINS_TOKEN:-your-api-token}"

echo "🔧 Jenkins Pipeline Configuration Setup"
echo "========================================"

# Function to check if Jenkins is accessible
check_jenkins() {
    echo "✓ Checking Jenkins connectivity..."
    if ! curl -s -u "${JENKINS_USER}:${JENKINS_TOKEN}" "${JENKINS_URL}/api/json" > /dev/null; then
        echo "✗ Cannot connect to Jenkins. Check URL and credentials."
        exit 1
    fi
    echo "✓ Jenkins is accessible"
}

# Function to create credentials
create_credentials() {
    echo "✓ Creating credentials..."
    
    # This is a template - actual implementation requires Jenkins CLI or Groovy scripts
    echo "Manual steps required:"
    echo "  1. Go to ${JENKINS_URL}/credentials/store/system/domain/_/"
    echo "  2. Click 'Add Credentials'"
    echo "  3. Add docker-registry (username/password) with your Docker Hub credentials"
    echo "  4. Add sonarqube-token (secret text) with your SonarQube token"
}

# Function to install required plugins
install_plugins() {
    echo "✓ Required plugins:"
    echo "  - Pipeline"
    echo "  - Docker Pipeline"
    echo "  - Git"
    echo "  - JUnit"
    echo "  - HTML Publisher"
    echo "  - SonarQube Scanner"
    echo "  - Trivy (optional)"
    echo ""
    echo "Manual steps required:"
    echo "  1. Go to ${JENKINS_URL}/pluginManager/available"
    echo "  2. Search and install each plugin"
    echo "  3. Restart Jenkins"
}

# Function to create pipeline job
create_pipeline_job() {
    echo "✓ Creating pipeline job..."
    echo ""
    echo "Manual steps required:"
    echo "  1. Go to ${JENKINS_URL}/view/all/newJob"
    echo "  2. Enter Job name: 'SpringBoot-MongoDB-CRUD'"
    echo "  3. Select 'Pipeline' job type"
    echo "  4. Under 'Pipeline' section:"
    echo "     - Definition: 'Pipeline script from SCM'"
    echo "     - SCM: 'Git'"
    echo "     - Repository URL: 'https://github.com/YOUR_ORG/SpringBoot-MongoDB-Docker-Crud-Application.git'"
    echo "     - Branch: '*/main'"
    echo "     - Script Path: 'Jenkinsfile'"
    echo "  5. Save"
}

# Function to verify environment
verify_environment() {
    echo "✓ Verifying environment..."
    
    # Check Jenkins agent tools
    echo "  Checking required tools on Jenkins agent:"
    
    tools=("docker" "docker-compose" "mvn" "git" "curl")
    for tool in "${tools[@]}"; do
        if command -v "$tool" &> /dev/null; then
            version=$($tool --version 2>&1 | head -n1)
            echo "    ✓ $tool: $version"
        else
            echo "    ✗ $tool: NOT FOUND - please install"
        fi
    done
}

# Function to setup GitHub webhook
setup_webhook() {
    echo "✓ Setting up GitHub webhook..."
    echo ""
    echo "Manual steps required:"
    echo "  1. Go to your GitHub repository"
    echo "  2. Settings → Webhooks → Add webhook"
    echo "  3. Payload URL: ${JENKINS_URL}/github-webhook/"
    echo "  4. Content type: application/json"
    echo "  5. Select 'Push events'"
    echo "  6. Click 'Add webhook'"
}

# Main execution
main() {
    check_jenkins
    echo ""
    create_credentials
    echo ""
    install_plugins
    echo ""
    create_pipeline_job
    echo ""
    verify_environment
    echo ""
    setup_webhook
    echo ""
    echo "✅ Setup complete!"
    echo ""
    echo "Next steps:"
    echo "  1. Complete all manual steps above"
    echo "  2. Trigger first build: ${JENKINS_URL}/job/SpringBoot-MongoDB-CRUD/build"
    echo "  3. Monitor console output for build logs"
}

main "$@"
