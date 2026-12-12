output "instance_name" {
  description = "Name of the dev workstation VM."
  value       = module.workstation.instance_name
}

output "internal_ip" {
  description = "Private IP address of the dev workstation VM."
  value       = module.workstation.internal_ip
}

output "service_account_email" {
  description = "Dedicated service account email for the dev workstation."
  value       = module.iam.service_account_email
}

output "iap_ssh_command" {
  description = "Command to connect to the dev workstation over IAP."
  value       = module.workstation.iap_ssh_command
}

output "start_command" {
  description = "Command to start the dev workstation when stopped."
  value       = module.workstation.start_command
}

output "stop_command" {
  description = "Command to stop the dev workstation."
  value       = module.workstation.stop_command
}
