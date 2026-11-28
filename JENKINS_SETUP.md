# Jenkins Pipeline Configuration Guide

## Overview
This Jenkinsfile provides a complete CI/CD pipeline for the Spring Boot MongoDB CRUD application with Docker integration.

---

## Prerequisites

### Jenkins Setup
1. **Jenkins Plugins Required:**
   - Pipeline
   - Docker Pipeline
   - Git
   - JUnit
   - HTML Publisher
   - SonarQube Scanner
   - Trivy (optional, for security scanning)

2. **Jenkins Credentials to Configure:**
   - `docker-registry`: Docker Hub credentials (username/password)
   - `sonarqube-token`: SonarQube authentication token

3. **Tools Required on Jenkins Agent:**
   - Docker & Docker Compose
   - Maven 3.6+
   - Java 24
   - Git
   - curl

---

## Pipeline Stages

### 1. **Checkout**
- Clones repository from SCM (Git)
- Runs on all branches

### 2. **Build**
- Compiles Spring Boot application using Maven
- Skips tests for speed (tested separately)
- Outputs JAR to `target/`

### 3. **Unit Tests**
- Runs JUnit tests
- Publishes test results
- Generates code coverage report (JaCoCo)

### 4. **Code Quality - SonarQube**
- Runs on `main` branch only
- Analyzes code quality, security, and coverage
- Requires SonarQube server running

### 5. **Build Docker Image**
- Builds multi-stage Docker image
- Tags with build number and latest

### 6. **Security Scanning - Trivy**
- Scans Docker image for HIGH/CRITICAL vulnerabilities
- Non-blocking (allows pipeline to continue)
- Install Trivy: `curl https://github.com/aquasecurity/trivy/releases/download/v0.48.0/trivy_0.48.0_Linux-64bit.tar.gz | tar xz`

### 7. **Push Docker Image**
- Runs on `main` branch only
- Logs into Docker Registry
- Pushes image with build tag and latest tag

### 8. **Deploy - Docker Compose**
- Runs on `main` branch only
- Stops old containers
- Launches updated services
- Waits for services to stabilize

### 9. **Health Check**
- Verifies application is ready (30 attempts, 2s interval)
- Hits Spring Boot `/actuator/health` endpoint
- Fails deployment if not healthy

### 10. **Integration Tests**
- Runs on `main` branch only
- Tests API connectivity
- Validates MongoDB connectivity

### 11. **Cleanup**
- Runs only on failure
- Collects logs and stops containers

---

## Environment Variables

| Variable | Purpose |
|----------|---------|
| `DOCKER_REGISTRY` | Docker Hub credentials (Jenkins secret) |
| `DOCKER_USERNAME` | Extracted from credentials |
| `DOCKER_PASSWORD` | Extracted from credentials |
| `REGISTRY_URL` | Docker registry URL (default: docker.io) |
| `IMAGE_NAME` | Application image name |
| `IMAGE_TAG` | Build number (${BUILD_NUMBER}) |
| `SONAR_TOKEN` | SonarQube authentication (Jenkins secret) |
| `SONAR_HOST_URL` | SonarQube server URL |

---

## Setup Instructions

### 1. Configure Jenkins Credentials

#### Docker Hub Credentials:
1. Go to **Manage Jenkins** → **Manage Credentials**
2. Click **Global** → **Add Credentials**
3. Select **Username with password**
4. Enter Docker Hub username/password
5. ID: `docker-registry`

#### SonarQube Token:
1. Repeat steps 1-2
2. Select **Secret text**
3. Paste SonarQube token
4. ID: `sonarqube-token`

### 2. Create New Pipeline Job

1. **New Item** → Enter job name
2. **Pipeline** job type
3. In **Pipeline** section:
   - Definition: **Pipeline script from SCM**
   - SCM: **Git**
   - Repository URL: `https://github.com/YourOrg/SpringBoot-MongoDB-Docker-Crud-Application.git`
   - Branch: `*/main`
   - Script Path: `Jenkinsfile`

4. **Save**

### 3. Install Trivy (Optional)

On Jenkins agent/controller:
```bash
wget https://github.com/aquasecurity/trivy/releases/download/v0.48.0/trivy_0.48.0_Linux-64bit.tar.gz
tar xzf trivy_0.48.0_Linux-64bit.tar.gz
sudo mv trivy /usr/local/bin/
trivy --version
```

### 4. Configure SonarQube (Optional)

1. Install SonarQube locally or use cloud instance
2. Create project token
3. Store token in Jenkins credentials
4. Update `SONAR_HOST_URL` in Jenkinsfile

---

## Docker Compose Deployment

The pipeline uses your existing `docker-compose.yml`:
- **MongoDB**: Service for data persistence
- **Spring App**: Service running on port 8080
- Automatic health checks via compose `healthcheck`
- Network isolation with default compose network

---

## Monitoring & Logs

View pipeline execution:
1. Click job name in Jenkins
2. Click build number
3. **Console Output** shows real-time logs
4. **Test Results** shows JUnit reports
5. **Code Coverage Report** shows JaCoCo coverage

---

## Triggering the Pipeline

### Manual Trigger
Click **Build Now** button in Jenkins UI

### Auto-Trigger (Webhook)
1. Go to repository settings (GitHub)
2. **Settings** → **Webhooks**
3. Add webhook: `http://your-jenkins-url/github-webhook/`
4. Select **Push events**

### Poll SCM
Configure in Jenkins job:
- **Build Triggers** → **Poll SCM**
- Schedule: `H/15 * * * *` (every 15 minutes)

---

## Troubleshooting

### Docker Login Fails
- Verify credentials in Jenkins: `docker login -u username`
- Check Docker Hub account permissions

### Application Not Starting
- Run: `docker logs spring-app`
- Check MongoDB connectivity: `docker logs mongodb`
- Verify environment variables in docker-compose.yml

### Health Check Timeout
- Ensure Spring app exposes actuator: Add to `application.properties`:
  ```properties
  management.endpoints.web.exposure.include=health
  ```

### SonarQube Connection Error
- Verify SonarQube server is running
- Check `SONAR_HOST_URL` format
- Validate token permissions

---

## Best Practices

1. **Branch Protection**: Require PR approvals before deploying to main
2. **Secrets Management**: Use Jenkins credentials, not hardcoded values
3. **Cleanup**: Docker images can accumulate; add periodic `docker system prune`
4. **Notifications**: Add email/Slack notifications in `post` section
5. **Backup**: Backup Jenkins configuration and credentials regularly

---

## Enhancement Ideas

1. Add **performance testing** stage (JMeter)
2. Add **DAST** (Dynamic Application Security Testing)
3. Configure **multi-environment** deployments (dev/staging/prod)
4. Add **rollback** capability on failed health checks
5. Integrate with **Kubernetes** for orchestration
6. Add **container registry cleanup** (remove old images)
7. Configure **database backups** before deployments
