#!/bin/bash
# ============================================================
# Manual Deploy Script
# ============================================================
# Usage: ./scripts/deploy-local.sh
# Builds image, pushes to ACR, and restarts ACI.
# ============================================================

set -e

echo "================================================"
echo "  Docker + ACI - Manual Deploy"
echo "================================================"

# Check prerequisites
command -v docker >/dev/null 2>&1 || { echo "Docker is required. Install from docker.com"; exit 1; }
command -v az >/dev/null 2>&1 || { echo "Azure CLI is required."; exit 1; }
command -v terraform >/dev/null 2>&1 || { echo "Terraform is required."; exit 1; }

# Get Terraform outputs
cd terraform
ACR_SERVER=$(terraform output -raw acr_login_server 2>/dev/null)
ACR_NAME=$(terraform output -raw acr_name 2>/dev/null)
RG_NAME=$(terraform output -raw resource_group_name 2>/dev/null)

if [ -z "$ACR_SERVER" ]; then
    echo "Error: Could not get Terraform outputs. Run 'terraform apply' first."
    exit 1
fi

cd ..

echo ""
echo "  ACR:    $ACR_SERVER"
echo "  RG:     $RG_NAME"
echo ""

# Login to ACR
echo "--- Logging in to ACR ---"
az acr login --name "$ACR_NAME"

# Build image
TAG=$(date +%Y%m%d-%H%M%S)
echo ""
echo "--- Building image (tag: $TAG) ---"
docker build -t "$ACR_SERVER/app:$TAG" -t "$ACR_SERVER/app:latest" .

# Push to ACR
echo ""
echo "--- Pushing to ACR ---"
docker push "$ACR_SERVER/app:$TAG"
docker push "$ACR_SERVER/app:latest"

# Restart ACI to pull new image
echo ""
echo "--- Restarting container ---"
ACI_NAME=$(az container list --resource-group "$RG_NAME" --query "[0].name" -o tsv)
az container restart --name "$ACI_NAME" --resource-group "$RG_NAME"

echo ""
echo "--- Waiting for container to start ---"
sleep 20

# Get URL and test
APP_URL=$(az container show --name "$ACI_NAME" --resource-group "$RG_NAME" --query "ipAddress.fqdn" -o tsv)
echo ""
echo "  App URL: http://$APP_URL:8080"
echo ""
echo "  Testing health..."
curl -s "http://$APP_URL:8080/health" | python3 -m json.tool 2>/dev/null || echo "  (waiting for container to be ready)"

echo ""
echo "================================================"
echo "  Deploy complete!"
echo "================================================"
