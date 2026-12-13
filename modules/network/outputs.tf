output "network_self_link" {
  description = "Self link of the VPC network used by the workstation."
  value       = local.network_self_link
}

output "subnetwork_self_link" {
  description = "Self link of the subnetwork used by the workstation."
  value       = local.subnetwork_self_link
}

output "network_name" {
  description = "Name of the created VPC network, or null when using an existing VPC."
  value       = var.create_network ? google_compute_network.this[0].name : null
}

output "subnetwork_name" {
  description = "Name of the created subnetwork, or null when using an existing subnet."
  value       = var.create_network ? google_compute_subnetwork.this[0].name : null
}

output "nat_router_name" {
  description = "Name of the Cloud Router created for Cloud NAT, or null when Cloud NAT is disabled."
  value       = var.create_network && var.enable_cloud_nat ? google_compute_router.this[0].name : null
}

output "iap_firewall_rule_name" {
  description = "Name of the IAP ingress firewall rule, or null if firewall creation is disabled."
  value       = var.create_firewall_rules ? google_compute_firewall.allow_iap[0].name : null
}

output "target_tags" {
  description = "Network tags configured for IAP firewall targeting."
  value       = var.target_tags
}
