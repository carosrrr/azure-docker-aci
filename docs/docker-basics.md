# Docker Basics for Infrastructure Engineers

A quick reference for the Docker concepts used in this project.

## What is Docker?

Docker packages an application and all its dependencies into a "container" - a lightweight, portable unit that runs the same everywhere. Think of it as a VM but much lighter (no OS overhead, starts in seconds).

## Key Concepts

### Image vs Container
- **Image** = A blueprint (like a class in programming). Read-only.
- **Container** = A running instance of an image (like an object). Has state.

You build an **image** from a Dockerfile, then run one or more **containers** from it.

### Dockerfile
A text file with instructions to build an image. Each line creates a "layer":

```dockerfile
FROM python:3.12-slim    # Start from a base image
WORKDIR /app             # Set working directory
COPY . .                 # Copy files into the image
RUN pip install -r requirements.txt  # Install dependencies
CMD ["python", "app.py"] # Default command when container starts
```

### Multi-stage Build
Our Dockerfile uses two stages:
1. **Builder** - installs dependencies (heavy, has pip/gcc)
2. **Runtime** - copies only what's needed (small, clean)

This reduces the final image from ~400MB to ~90MB.

### .dockerignore
Like .gitignore but for Docker. Files listed here won't be copied into the image during `docker build`. Keeps images small and avoids leaking secrets.

## Essential Commands

```bash
# Build an image from Dockerfile in current directory
docker build -t myapp:1.0 .

# Run a container (foreground)
docker run -p 8080:8080 myapp:1.0

# Run a container (background)
docker run -d -p 8080:8080 --name myapp myapp:1.0

# List running containers
docker ps

# View container logs
docker logs myapp

# Stop a container
docker stop myapp

# Remove a container
docker rm myapp

# List images
docker images

# Remove an image
docker rmi myapp:1.0
```

## Azure Container Registry (ACR)

ACR is Azure's private Docker registry. Instead of Docker Hub (public), you push images to ACR (private, in your Azure subscription).

```bash
# Login to ACR
az acr login --name myregistry

# Tag image for ACR
docker tag myapp:1.0 myregistry.azurecr.io/myapp:1.0

# Push to ACR
docker push myregistry.azurecr.io/myapp:1.0
```

## Azure Container Instances (ACI)

ACI runs containers without managing VMs. You tell Azure "run this image" and it handles everything. It is ideal for simple workloads, batch jobs, dev/test, and APIs that don't need Kubernetes complexity.

Key features:
- Public IP with DNS name
- Pulls images from ACR
- Health probes (liveness checks)
- Logs sent to Log Analytics
- Pay per second of execution

## When to Use What

| Need | Solution |
|------|----------|
| Simple API or worker | ACI |
| Multiple containers that talk to each other | ACI (container group) or AKS |
| Auto-scaling, complex routing | AKS (Kubernetes) |
| Serverless (event-driven) | Azure Container Apps |
| Batch processing | ACI with restart policy "Never" |
