output "resource_policy_self_link" {
  description = "Self link of the GCE Instance Schedule resource policy, or null when disabled."
  value       = var.enable_schedule ? google_compute_resource_policy.instance_schedule[0].self_link : null
}

output "resource_policy_id" {
  description = "Resource ID of the GCE Instance Schedule resource policy, or null when disabled."
  value       = var.enable_schedule ? google_compute_resource_policy.instance_schedule[0].id : null
}

output "resource_policy_name" {
  description = "Name of the GCE Instance Schedule resource policy, or null when disabled."
  value       = var.enable_schedule ? google_compute_resource_policy.instance_schedule[0].name : null
}
