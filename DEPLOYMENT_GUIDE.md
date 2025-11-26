# Deployment Guide: Flask App on GCP Cloud Run

## Architecture Overview

This deployment creates a production-ready infrastructure with:
- **Private VPC**: Application runs in private subnets (10.0.1.0/24, 10.0.2.0/24)
- **Cloud NAT**: Enables outbound traffic from private subnets
- **Cloud Run**: Serverless containerized Flask application
- **Cloud Build**: CI/CD pipeline for automated builds and deployments
- **Load Balancer**: Global HTTPS load balancer with CDN
- **Auto-scaling**: Min 3 instances, Max 100 instances
- **High Availability**: Multiple zones, health checks, auto-recovery
- **Artifact Registry**: Secure Docker image repository

## Prerequisites

1. GCP Project: `groovy-student-475217-a3`
2. Terraform >= 1.0
3. Google Cloud SDK installed
4. Docker installed (for local testing)

## Deployment Steps

### 1. Authenticate with GCP
```bash
gcloud auth login
gcloud config set project groovy-student-475217-a3
```

### 2. Initialize Terraform
```bash
terraform init
```

### 3. Review the Plan
```bash
terraform plan
```

### 4. Apply Infrastructure
```bash
terraform apply
```

### 5. Build and Deploy with Cloud Build

#### Option A: Trigger manually
```bash
gcloud builds submit \
  --config cloudbuild.yaml \
  --substitutions _REGION=us-central1,_REPO_NAME=simple-app-docker,_IMAGE_NAME=simple-app
```

#### Option B: Set up Git integration
1. Push code to GitHub
2. Connect repository to Cloud Build in GCP Console
3. Create build trigger for automatic deployments

### 6. Configure Cloud Build Trigger (in GCP Console)
1. Go to Cloud Build → Triggers
2. Click "Connect Repository"
3. Select GitHub and authenticate
4. Select your repository
5. Click "Create a trigger"
6. Set trigger name: `simple-app-build`
7. Set build configuration: `Cloud Build configuration file (cloudbuild.yaml)`
8. Click "Create"

## Verification

### Check Terraform Outputs
```bash
terraform output
```

You'll get:
- `load_balancer_ip`: Public IP to access your app
- `cloud_run_service_url`: Direct Cloud Run URL
- `artifact_registry_repo`: Docker repository URL

### Test the Application
```bash
# Via Load Balancer
curl https://[load_balancer_ip]

# Via Cloud Run (direct)
curl https://[cloud_run_service_url]
```

### Monitor Logs
```bash
gcloud run logs read simple-app --region us-central1 --limit 50

# Or in Cloud Console
# Navigation → Cloud Run → simple-app → Logs
```

### Check Auto-scaling
```bash
gcloud run services describe simple-app --region us-central1

# Or in Cloud Console
# Navigation → Cloud Run → simple-app → Metrics
```

## Key Features

### Auto-scaling Configuration
- **Min Instances**: 3 (always running)
- **Max Instances**: 100
- **Target CPU**: 70% utilization
- **Request Rate**: 100 requests per endpoint

### Networking
- Private subnets ensure no direct internet access to compute resources
- Cloud NAT provides secure outbound connectivity
- Load Balancer handles all inbound traffic

### Security
- Service accounts with minimal permissions
- HTTPS enforced (HTTP redirects to HTTPS)
- Private IP Google Access enabled
- Health checks monitor application availability

## Cost Optimization

- **Cloud Run**: Charges only for execution time (0% idle time cost)
- **CDN**: Caches static content, reduces origin requests
- **Auto-scaling**: Scales down to minimum 3 instances during low traffic
- **Resource limits**: 1 CPU, 512 MB memory (adjust as needed)

## Making Updates

### Option 1: Git Push (Recommended)
```bash
git add .
git commit -m "Update app"
git push origin main
```
Cloud Build automatically triggers and deploys.

### Option 2: Manual Build
```bash
gcloud builds submit --config cloudbuild.yaml
```

### Option 3: Direct Cloud Run Deploy
```bash
gcloud run deploy simple-app \
  --image us-central1-docker.pkg.dev/groovy-student-475217-a3/simple-app-docker/simple-app:latest \
  --region us-central1 \
  --allow-unauthenticated
```

## Troubleshooting

### Cloud Build Fails
```bash
gcloud builds log [BUILD_ID]
```

### Cloud Run Service Not Responding
```bash
gcloud run services describe simple-app --region us-central1
```

### Health Checks Failing
- Check application logs: `gcloud run logs read simple-app`
- Ensure app responds to GET / with 200 status
- Check port 5000 is exposed

### High Latency
- Check `cloud_run_service_url` response time directly
- Verify CDN is enabled
- Check regional load distribution

## Cleanup

To destroy all resources:
```bash
terraform destroy
```

Confirm deletion when prompted.
