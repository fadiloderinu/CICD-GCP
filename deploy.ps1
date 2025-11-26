# Deployment script for GCP Cloud Run

$PROJECT_ID = "groovy-student-475217-a3"
$REGION = "us-central1"
$REPO_NAME = "simple-app-docker"
$IMAGE_NAME = "simple-app"
$IMAGE_TAG = "latest"

Write-Host "=== Starting Deployment ===" -ForegroundColor Green

# Step 1: Configure Docker to authenticate with Artifact Registry
Write-Host "`n[1/4] Configuring Docker authentication..." -ForegroundColor Cyan
gcloud auth configure-docker "$REGION-docker.pkg.dev"

# Step 2: Build Docker image
Write-Host "`n[2/4] Building Docker image..." -ForegroundColor Cyan
$IMAGE_URL = "$REGION-docker.pkg.dev/$PROJECT_ID/$REPO_NAME/$($IMAGE_NAME):$IMAGE_TAG"
docker build -t $IMAGE_URL .

if ($LASTEXITCODE -ne 0) {
    Write-Host "Docker build failed!" -ForegroundColor Red
    exit 1
}

# Step 3: Push image to Artifact Registry
Write-Host "`n[3/4] Pushing image to Artifact Registry..." -ForegroundColor Cyan
docker push $IMAGE_URL

if ($LASTEXITCODE -ne 0) {
    Write-Host "Docker push failed!" -ForegroundColor Red
    exit 1
}

# Step 4: Deploy with Terraform
Write-Host "`n[4/4] Deploying with Terraform..." -ForegroundColor Cyan
terraform apply -auto-approve

Write-Host "`n=== Deployment Complete ===" -ForegroundColor Green
Write-Host "`nTo get the load balancer IP, run:" -ForegroundColor Yellow
Write-Host "terraform output load_balancer_ip" -ForegroundColor Yellow
