variable "project_name" {
  description = "Project name for resource naming"
  type        = string
  default     = "dockeraci"
}

variable "environment" {
  description = "Environment: dev or prod"
  type        = string
  default     = "dev"
}

variable "location" {
  description = "Azure region"
  type        = string
  default     = "eastus"
}

variable "image_tag" {
  description = "Docker image tag to deploy"
  type        = string
  default     = "latest"
}

variable "container_cpu" {
  description = "CPU cores for the container (e.g., 0.5, 1, 2)"
  type        = number
  default     = 0.5
}

variable "container_memory" {
  description = "Memory in GB for the container (e.g., 0.5, 1, 2)"
  type        = number
  default     = 0.5
}
