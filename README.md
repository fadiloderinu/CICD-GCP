# Flask App Deployment on GCP Cloud Run

## Overview

This project deploys a Flask web application on Google Cloud Platform (GCP) using Cloud Run with a public-facing load balancer. The infrastructure is defined using Terraform and automated deployment is handled through Cloud Build.

**Project ID:** `groovy-student-475217-a3`  
**Region:** `us-central1`  
**Application:** Simple Flask web service

---

## Architecture

```
┌─────────────────────────────────────────────────────────────┐
│                    Internet Users                            │
└──────────────────────────┬──────────────────────────────────┘
                           │
                    ┌──────▼──────┐
                    │ Load Balancer│ (Public IP - Port 80)
                    └──────┬──────┘
                           │
            ┌──────────────┴──────────────┐
            │                             │
      ┌─────▼─────┐            ┌────────▼────────┐
      │ Cloud Run  │            │  Cloud Run      │
      │ Instance 1 │  ......    │  Instance N     │
      └───────────┘            └─────────────────┘
         (Min: 3 instances, Max: 100 instances)
            │
      ┌─────▼──────────────┐
      │   Custom VPC       │
      │ ┌────────────────┐ │
      │ │ Private Subnet1│ │ (10.0.1.0/24)
      │ │ Private Subnet2│ │ (10.0.2.0/24)
      │ └────────────────┘ │
      └────────────────────┘
            │
      ┌─────▼────────────┐
      │ Artifact Registry│
      │  Docker Images   │
      └──────────────────┘
```

---

## Features

✅ **Serverless Deployment** - Cloud Run handles all infrastructure  
✅ **Auto-scaling** - Automatically scales from 3 to 100 instances based on demand  
✅ **High Availability** - Minimum 3 instances always running  
✅ **Private VPC** - Application runs in custom VPC with private subnets  
✅ **Public Load Balancer** - Global HTTP load balancer for public access  
✅ **CI/CD Pipeline** - Cloud Build for automated builds and deployments  
✅ **Docker Containerization** - Packaged as Docker container  
✅ **Artifact Registry** - Secure private Docker image repository  

---

## Prerequisites

### Required Tools
- **Google Cloud SDK** (`gcloud`)
- **Terraform** >= 1.0
- **Docker Desktop** (for local building and testing)
- **Git** (for version control)
- **PowerShell 5.1+** (for running deployment scripts)

### GCP Setup
1. Create a GCP Project (already done: `groovy-student-475217-a3`)
2. Enable billing on the project
3. Create a service account with appropriate permissions (optional, for CI/CD)

### Installation

**Google Cloud SDK:**
```powershell
# Download and install from: https://cloud.google.com/sdk/docs/install
gcloud init
gcloud auth login
gcloud config set project groovy-student-475217-a3
```

**Terraform:**
```powershell
# Download from: https://www.terraform.io/downloads.html
# Add to PATH and verify
terraform version
```

**Docker Desktop:**
```powershell
# Download from: https://www.docker.com/products/docker-desktop
# Verify installation
docker --version
```

---

## Project Structure

```
CICD-GCP/
├── app.py                    # Flask application
├── requirements.txt          # Python dependencies
├── Dockerfile               # Docker image definition
├── main.tf                  # Terraform infrastructure code
├── cloudbuild.yaml          # Cloud Build CI/CD configuration
├── deploy.ps1               # PowerShell deployment script
├── README.md                # This file
└── DEPLOYMENT_GUIDE.md      # Detailed deployment guide
```

---

## Quick Start

### 1. Authenticate with GCP

```powershell
gcloud auth login
gcloud auth application-default login
gcloud config set project groovy-student-475217-a3
```

### 2. Initialize Terraform

```powershell
cd "c:\Users\fadil\Terraform GCP\CICD-GCP"
terraform init
```

### 3. Deploy Application

**Option A: Using deployment script (Recommended)**
```powershell
Set-ExecutionPolicy -ExecutionPolicy Bypass -Scope Process
.\deploy.ps1
```

**Option B: Manual deployment**
```powershell
# Step 1: Configure Docker authentication
gcloud auth configure-docker us-central1-docker.pkg.dev

# Step 2: Build and push Docker image
$IMAGE_URL = "us-central1-docker.pkg.dev/groovy-student-475217-a3/simple-app-docker/simple-app:latest"
docker build -t $IMAGE_URL .
docker push $IMAGE_URL

# Step 3: Deploy infrastructure
terraform apply -auto-approve
```

### 4. Get Your Application URL

```powershell
# Public IP from Load Balancer
terraform output load_balancer_ip

# Direct Cloud Run URL
terraform output cloud_run_url
```

Access your app:
```
http://<load_balancer_ip>
```

---

## File Descriptions

### app.py
Simple Flask web application that responds with a greeting message.
```python
from flask import Flask
app = Flask(__name__)

@app.route('/')
def hello():
    return "Hello. This is Fadil Oderinu's ECS Container."

if __name__ == '__main__':
    app.run(host='0.0.0.0', port=5000, debug=True)
```

### requirements.txt
Python package dependencies.
```
Flask==3.0.0
```

### Dockerfile
Containerizes the Flask application.
- Base image: `python:3.11-slim`
- Working directory: `/app`
- Exposed port: `5000`

### main.tf
Terraform Infrastructure as Code that creates:
- **APIs:** Enables required GCP services
- **VPC & Subnets:** Custom VPC with 2 private subnets
- **Artifact Registry:** Docker image repository
- **Cloud Run:** Serverless application with auto-scaling
- **Load Balancer:** Global HTTP load balancer
- **Networking:** Regional network endpoint group

### cloudbuild.yaml
Cloud Build pipeline configuration that:
1. Builds Docker image
2. Pushes to Artifact Registry
3. Deploys to Cloud Run

### deploy.ps1
PowerShell script that automates:
1. Docker authentication
2. Image building
3. Image pushing
4. Terraform deployment

---

## Deployment Configuration

### Cloud Run Settings
- **Min Instances:** 3 (always running for fast response)
- **Max Instances:** 100 (scales up under load)
- **Memory:** 512 MB per instance
- **CPU:** 1 CPU per instance
- **Timeout:** 60 seconds per request
- **Port:** 5000

### VPC Configuration
- **VPC Name:** `simple-app-vpc`
- **Subnet 1:** `10.0.1.0/24` (primary)
- **Subnet 2:** `10.0.2.0/24` (HA backup)
- **Private IP Google Access:** Enabled

### Load Balancer
- **Protocol:** HTTP (Port 80)
- **Type:** Global external load balancer
- **Balancing Mode:** UTILIZATION (for serverless NEG)
- **Region:** us-central1

---

## Monitoring and Logs

### View Cloud Run Logs
```powershell
# Real-time logs
gcloud run logs read simple-app --region us-central1 --limit 50

# Follow logs
gcloud run logs read simple-app --region us-central1 --tail
```

### Monitor Auto-scaling
```powershell
gcloud run services describe simple-app --region us-central1

# View in Cloud Console
# Navigation → Cloud Run → simple-app → Metrics
```

### Check Load Balancer Status
```powershell
# View backend health
gcloud compute backend-services get-health simple-app-backend --global

# Check forwarding rule
gcloud compute forwarding-rules describe simple-app-fwd-rule --global
```

---

## Updating Your Application

### Method 1: Git Push (With Cloud Build Integration)
```powershell
git add .
git commit -m "Update app"
git push origin main
```
Cloud Build automatically triggers on push.

### Method 2: Manual Rebuild and Deploy
```powershell
.\deploy.ps1
```

### Method 3: Direct Cloud Run Deploy
```powershell
$IMAGE_URL = "us-central1-docker.pkg.dev/groovy-student-475217-a3/simple-app-docker/simple-app:latest"
docker build -t $IMAGE_URL .
docker push $IMAGE_URL
gcloud run deploy simple-app --image $IMAGE_URL --region us-central1 --allow-unauthenticated
```

---

## Testing

### Local Testing (Before Deployment)
```powershell
# Install dependencies
pip install -r requirements.txt

# Run Flask app locally
python app.py

# Test in another terminal
curl http://localhost:5000
```

### Testing Deployed Application
```powershell
# Get load balancer IP
$LB_IP = terraform output -raw load_balancer_ip

# Test via load balancer
curl "http://$LB_IP"

# Test direct Cloud Run URL
$CLOUD_RUN_URL = terraform output -raw cloud_run_url
curl "$CLOUD_RUN_URL"
```

---

## Troubleshooting

### Issue: "Image not found" error
**Solution:** Ensure image is built and pushed before Terraform apply
```powershell
gcloud auth configure-docker us-central1-docker.pkg.dev
$IMAGE_URL = "us-central1-docker.pkg.dev/groovy-student-475217-a3/simple-app-docker/simple-app:latest"
docker build -t $IMAGE_URL .
docker push $IMAGE_URL
```

### Issue: Cloud Run service not responding
**Solution:** Check logs and verify app is listening on port 5000
```powershell
gcloud run logs read simple-app --region us-central1 --limit 20
```

### Issue: Load balancer returns 502 Bad Gateway
**Solution:** Verify backend health
```powershell
gcloud compute backend-services get-health simple-app-backend --global
```

### Issue: Terraform state issues
**Solution:** Reinitialize Terraform
```powershell
rm -r .terraform
rm .terraform.lock.hcl
terraform init
```

---

## Cost Estimation

**Cloud Run:**
- Invocations: Free tier + pay-per-invocation
- Memory/CPU: $0.00002400 per GB-second
- Minimum 3 instances running = ~$8-15/month baseline

**Load Balancer:**
- ~$0.025/hour = ~$18/month
- Backend traffic: ~$0.01 per million requests

**Artifact Registry:**
- Storage: ~$0.10 per GB/month
- Network egress: $0.12 per GB

**Total Estimate:** $30-50/month for light traffic

---

## Cleaning Up

### Destroy All Resources
```powershell
terraform destroy
```

### Delete Individual Resources
```powershell
# Delete Cloud Run service
gcloud run services delete simple-app --region us-central1

# Delete Artifact Registry
gcloud artifacts repositories delete simple-app-docker --location us-central1

# Delete load balancer
gcloud compute forwarding-rules delete simple-app-fwd-rule --global
gcloud compute target-http-proxies delete simple-app-http-proxy
gcloud compute url-maps delete simple-app-urlmap
gcloud compute backend-services delete simple-app-backend --global
```

---

## Best Practices

✅ **Security:**
- Use service accounts with minimal permissions
- Enable Cloud Armor for DDoS protection
- Use private subnets for compute resources

✅ **Performance:**
- Set appropriate min/max instances based on traffic
- Use Cloud CDN for static content (if applicable)
- Monitor and adjust resource limits

✅ **Cost:**
- Use min instances only when necessary
- Monitor usage with Cloud Billing
- Set up budget alerts

✅ **Reliability:**
- Enable Cloud Run's automatic retries
- Set up proper health checks
- Monitor error rates and latency

---

## Support & Documentation

- **GCP Documentation:** https://cloud.google.com/docs
- **Cloud Run Guide:** https://cloud.google.com/run/docs
- **Terraform GCP Provider:** https://registry.terraform.io/providers/hashicorp/google/latest
- **Cloud Build:** https://cloud.google.com/build/docs

---

## Notes

- This deployment uses HTTP (not HTTPS). To add SSL, implement Cloud Armor and managed SSL certificates.
- Cloud Run is a fully managed serverless platform - no VMs to manage.
- Auto-scaling can scale to 0 instances to save costs (set `minScale` to 0).
- All infrastructure is defined as code using Terraform for easy reproducibility.

---

## Author
Deployment configured for Fadil Oderinu's ECS Container application.

**Last Updated:** November 26, 2025
