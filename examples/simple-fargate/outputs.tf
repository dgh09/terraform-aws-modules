output "url" {
  description = "Open this in a browser once the service is healthy."
  value       = "http://${module.app.alb_dns_name}"
}

output "cluster_name" {
  value = module.app.cluster_name
}

output "log_group_name" {
  value = module.app.log_group_name
}
