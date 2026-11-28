# Jenkins Configuration - Quick Reference

## Files Created/Updated

1. **Jenkinsfile** - Complete CI/CD pipeline with 11 stages
2. **docker-compose.yml** - Enhanced with health checks and logging
3. **pom.xml** - Added JaCoCo coverage & SonarQube plugins
4. **JENKINS_SETUP.md** - Detailed setup guide
5. **scripts/setup-jenkins.sh** - Automated setup checker

---

## Quick Start (5 minutes)

### Step 1: Create Jenkins Job
```bash
# In Jenkins UI:
# 1. New Item → Pipeline
# 2. Name: "SpringBoot-MongoDB-CRUD"
# 3. Pipeline > Definition: "Pipeline script from SCM"
# 4. SCM: Git
# 5. Repository URL: https://github.com/YOUR_ORG/SpringBoot-MongoDB-Docker-Crud-Application.git
# 6. Branch: */main
# 7. Script Path: Jenkinsfile
# 8. Save
```

### Step 2: Add Credentials
```bash
# In Jenkins: Manage Jenkins → Credentials → System → Global
# Add 2 credentials:
# 1. docker-registry (username/password) - Docker Hub login
# 2. sonarqube-token (secret text) - SonarQube API token
```

### Step 3: Install Plugins
```bash
# In Jenkins: Manage Jenkins → Manage Plugins → Available
# Install: Pipeline, Docker Pipeline, Git, JUnit, HTML Publisher
```

### Step 4: Build
```bash
# In Jenkins job page: Build Now
# Monitor Console Output for execution
```

---

## Pipeline Stages Overview

| Stage | Trigger | Purpose |
|-------|---------|---------|
| Checkout | All | Clone repo |
| Build | All | Maven compile |
| Unit Tests | All | Run JUnit tests |
| Code Quality | main only | SonarQube analysis |
| Build Docker | All | Create image |
| Security Scan | All | Trivy scan (optional) |
| Push Docker | main only | Upload to registry |
| Deploy | main only | docker-compose up |
| Health Check | main only | Verify readiness |
| Integration Tests | main only | API connectivity |
| Cleanup | On failure | Stop containers |

---

## Environment Variables to Set

Update Jenkinsfile with your values:
```groovy
DOCKER_USERNAME = "your-docker-hub-username"
DOCKER_REGISTRY = "docker.io"
SONAR_HOST_URL = "http://your-sonarqube-server:9000"
IMAGE_NAME = "your-org/springboot-mongodb-crud"
```

---

## Testing Locally

```bash
# Build and test locally before pushing to Jenkins
docker-compose down
docker-compose up --build

# Test API
curl http://localhost:8080/actuator/health
curl http://localhost:8080/api/books

# View logs
docker-compose logs -f app
docker-compose logs -f mongodb
```

---

## Troubleshooting

### Build Fails - Maven Error
```bash
# Check Java version (needs 24)
java -version

# Run locally
./mvnw clean package
```

### Docker Push Fails
```bash
# Verify Docker credentials in Jenkins
# Test locally: docker login -u username
# Check Docker Hub permissions
```

### Application Won't Start
```bash
# Check MongoDB is ready
docker logs mongodb

# View app logs
docker logs spring-app

# Verify connectivity
docker exec spring-app curl http://localhost:8080/actuator/health
```

### Health Check Timeout
```bash
# Add to application.properties
management.endpoints.web.exposure.include=health

# Rebuild: mvn clean package
```

---

## Monitoring Pipeline

### Jenkins Dashboard
- Job page shows last 10 builds
- Click build number for detailed logs
- Console Output shows real-time execution

### Artifacts
- Built JAR stored in Jenkins workspace
- Available for download from build page

### Test Results
- JUnit reports in Test Results section
- Code coverage in Code Coverage Report link

### SonarQube Dashboard
- View at: http://your-sonarqube:9000
- Project: springboot-mongodb-crud
- Shows code quality, coverage, bugs

---

## Production Checklist

- [ ] Docker credentials configured in Jenkins
- [ ] SonarQube server running (if using code quality stage)
- [ ] GitHub webhook configured (if using auto-trigger)
- [ ] Branch protection rules on main
- [ ] Backup strategy for MongoDB data
- [ ] Monitoring/logging setup
- [ ] Health check endpoints verified
- [ ] Security scanning (Trivy) installed
- [ ] Email/Slack notifications configured
- [ ] Database indexes optimized

---

## Common Customizations

### Add Email Notifications
```groovy
post {
    failure {
        emailext(
            subject: "Build Failed: ${JOB_NAME} #${BUILD_NUMBER}",
            body: "${BUILD_LOG}",
            to: "team@example.com"
        )
    }
}
```

### Add Slack Notifications
```groovy
post {
    always {
        slackSend(
            channel: '#ci-builds',
            message: "Build ${BUILD_NUMBER}: ${currentBuild.result}"
        )
    }
}
```

### Deploy to Multiple Environments
```groovy
stage('Deploy to Staging') {
    when { branch 'develop' }
    steps { sh 'docker-compose -f docker-compose.staging.yml up -d' }
}

stage('Deploy to Production') {
    when { branch 'main' }
    input 'Deploy to production?'
    steps { sh 'docker-compose -f docker-compose.prod.yml up -d' }
}
```

### Add Kubernetes Deployment
```groovy
stage('Deploy to K8s') {
    steps {
        sh 'kubectl apply -f k8s/'
        sh 'kubectl rollout status deployment/spring-app'
    }
}
```

---

## Resources

- Jenkins Docs: https://www.jenkins.io/doc/
- Docker Compose: https://docs.docker.com/compose/
- Spring Boot Actuator: https://spring.io/guides/gs/actuator-service/
- SonarQube: https://docs.sonarqube.org/
- Trivy Scanner: https://aquasecurity.github.io/trivy/

---

## Support

For issues or customization:
1. Check JENKINS_SETUP.md for detailed guide
2. Review pipeline logs in Jenkins UI
3. Test stages locally with docker-compose
4. Verify all Jenkins credentials are correct
5. Ensure Jenkins agent has required tools installed
