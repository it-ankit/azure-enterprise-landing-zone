output "web_public_ip" {
  value = module.web_vm.public_ip
}

output "app_private_ip" {
  value = module.app_vm.private_ip
}

output "db_private_ip" {
  value = module.db_vm.private_ip
}

output "log_analytics_workspace_id" {
  value = module.monitoring.workspace_id
}
