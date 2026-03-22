# ============================================================
# Azure Container Registry + Container Instance
# ============================================================

locals {
  name_prefix = "${var.project_name}-${var.environment}"
  # ACR names must be alphanumeric only, globally unique
  acr_name = "acr${replace(var.project_name, "-", "")}${var.environment}${substr(md5(local.name_prefix), 0, 4)}"
  common_tags = {
    Environment = var.environment
    Project     = var.project_name
    ManagedBy   = "Terraform"
  }
}

# --- Resource Group ---
resource "azurerm_resource_group" "main" {
  name     = "rg-${local.name_prefix}"
  location = var.location
  tags     = local.common_tags
}

# --- Log Analytics (for container logs) ---
resource "azurerm_log_analytics_workspace" "main" {
  name                = "log-${local.name_prefix}"
  resource_group_name = azurerm_resource_group.main.name
  location            = azurerm_resource_group.main.location
  sku                 = "PerGB2018"
  retention_in_days   = 30
  tags                = local.common_tags
}

# --- Azure Container Registry ---
resource "azurerm_container_registry" "main" {
  name                = local.acr_name
  resource_group_name = azurerm_resource_group.main.name
  location            = azurerm_resource_group.main.location
  sku                 = "Basic"
  admin_enabled       = true  # Needed for ACI to pull images
  tags                = local.common_tags
}

# --- Azure Container Instance ---
resource "azurerm_container_group" "main" {
  name                = "aci-${local.name_prefix}"
  resource_group_name = azurerm_resource_group.main.name
  location            = azurerm_resource_group.main.location
  os_type             = "Linux"
  restart_policy      = "Always"
  ip_address_type     = "Public"
  dns_name_label      = "aci-${local.name_prefix}"
  tags                = local.common_tags

  # ACR credentials
  image_registry_credential {
    server   = azurerm_container_registry.main.login_server
    username = azurerm_container_registry.main.admin_username
    password = azurerm_container_registry.main.admin_password
  }

  container {
    name   = "app"
    image  = "${azurerm_container_registry.main.login_server}/app:${var.image_tag}"
    cpu    = var.container_cpu
    memory = var.container_memory

    ports {
      port     = 8080
      protocol = "TCP"
    }

    environment_variables = {
      ENVIRONMENT = var.environment
      APP_VERSION = var.image_tag
    }

    # Liveness probe - restarts container if unhealthy
    liveness_probe {
      http_get {
        path   = "/health"
        port   = 8080
        scheme = "Http"
      }
      initial_delay_seconds = 15
      period_seconds        = 10
      failure_threshold     = 3
    }
  }

  # Send container logs to Log Analytics
  diagnostics {
    log_analytics {
      workspace_id  = azurerm_log_analytics_workspace.main.workspace_id
      workspace_key = azurerm_log_analytics_workspace.main.primary_shared_key
      log_type      = "ContainerInsights"
    }
  }
}
