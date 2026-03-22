# Docker + Azure Container Instance

A complete containerization and deployment project. Builds a Docker image, pushes it to Azure Container Registry (ACR), and deploys it to Azure Container Instances (ACI) using both Terraform and a GitHub Actions CI/CD pipeline.

## Architecture

```
Source Code
    |
    v
+------------------+     docker push     +---------------------------+
|  Docker Build    | ------------------> | Azure Container Registry  |
|  (GitHub Actions)|                     | (ACR)                     |
+------------------+                     +---------------------------+
                                                    |
                                              docker pull
                                                    |
                                                    v
                                         +---------------------------+
                                         | Azure Container Instance  |
                                         | (ACI)                     |
                                         | - Public IP               |
                                         | - 0.5 CPU, 512MB RAM     |
                                         | - Health probe            |
                                         +---------------------------+
                                                    |
                                                    v
                                           https://your-app.region.azurecontainer.io
```

## What's Included

### Sample Application (`app/`)
A lightweight Python Flask API that returns system health information. Simple on purpose - the focus is on the container and infrastructure, not the app.

**Endpoints:**
- `GET /` - Welcome page
- `GET /health` - Health check (used by ACI health probe)
- `GET /info` - Container metadata (hostname, uptime, environment)

### Docker (`Dockerfile`)
Multi-stage build for minimal image size. Uses Python slim base, non-root user, and health check built in.

### Infrastructure (`terraform/`)
Terraform code that provisions:
- Azure Container Registry (ACR)
- Azure Container Instance (ACI) pulling from ACR
- Log Analytics for container logs

### CI/CD Pipeline (`.github/workflows/`)
GitHub Actions workflow that:
1. Builds the Docker image
2. Pushes to ACR
3. Deploys to ACI
4. Validates the deployment is healthy

## Project Structure

```
azure-docker-aci/
|
+-- app/
|   +-- app.py                   # Flask application
|   +-- requirements.txt         # Python dependencies
|
+-- Dockerfile                   # Multi-stage Docker build
+-- .dockerignore
|
+-- terraform/
|   +-- main.tf                  # ACR + ACI infrastructure
|   +-- variables.tf
|   +-- outputs.tf
|   +-- providers.tf
|
+-- .github/
|   +-- workflows/
|       +-- build-deploy.yml     # CI/CD pipeline
|
+-- scripts/
|   +-- deploy-local.sh          # Manual deploy script
|
+-- docs/
|   +-- docker-basics.md         # Docker concepts for beginners
|
+-- .gitignore
+-- LICENSE
+-- README.md
```

## Quick Start (Local)

### 1. Build and run locally

```bash
# Build the image
docker build -t azure-docker-aci:local .

# Run the container
docker run -p 8080:8080 azure-docker-aci:local

# Test it
curl http://localhost:8080/health
```

### 2. Deploy to Azure (manual)

```bash
# Login to Azure
az login

# Deploy infrastructure
cd terraform
cp terraform.tfvars.example terraform.tfvars
# Edit terraform.tfvars with your values
terraform init
terraform apply

# Build and push image to ACR
ACR_NAME=$(terraform output -raw acr_login_server)
az acr login --name $ACR_NAME
docker build -t $ACR_NAME/app:latest ..
docker push $ACR_NAME/app:latest

# ACI will automatically pull the image
echo "App URL: $(terraform output -raw app_url)"
```

### 3. Deploy via CI/CD (automated)

Push to main branch and the GitHub Actions pipeline handles everything. See `docs/docker-basics.md` for pipeline setup.

## Docker Concepts Demonstrated

- **Multi-stage builds** - Separate build and runtime stages for smaller images
- **Non-root user** - Container runs as unprivileged user (security)
- **Health checks** - Built-in Docker HEALTHCHECK instruction
- **.dockerignore** - Exclude unnecessary files from build context
- **Layer caching** - Dependencies installed before code copy for faster rebuilds
- **Environment variables** - Configuration via env vars (12-factor app)

## Azure Concepts Demonstrated

- **ACR** - Private Docker registry in Azure
- **ACI** - Serverless container runtime (no VMs to manage)
- **Managed Identity** - ACR authentication without passwords
- **Health Probes** - ACI liveness checks on the container
- **Container Logs** - Centralized logging via Log Analytics

## Cost Estimate

| Resource | Estimated Cost |
|----------|---------------|
| ACR (Basic) | ~$5/month |
| ACI (0.5 CPU, 512MB) | ~$15/month (if running 24/7) |
| Log Analytics | Free (under 5GB) |
| **Total** | **~$20/month** |

Tip: Stop the ACI when not testing to save costs.

## License

MIT License - see [LICENSE](LICENSE) for details.

## Author

**Caio Santana** - IT Infrastructure & Cloud Engineer
- [LinkedIn](https://www.linkedin.com/in/caiosantana/)
- [GitHub](https://github.com/carosrrr)
- [Portfolio](https://carosrrr.github.io)
