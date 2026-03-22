output "acr_login_server" {
  description = "ACR login server URL"
  value       = azurerm_container_registry.main.login_server
}

output "acr_name" {
  description = "ACR name"
  value       = azurerm_container_registry.main.name
}

output "app_url" {
  description = "Public URL of the deployed container"
  value       = "http://${azurerm_container_group.main.fqdn}:8080"
}

output "app_ip" {
  description = "Public IP of the container"
  value       = azurerm_container_group.main.ip_address
}

output "resource_group_name" {
  value = azurerm_resource_group.main.name
}
