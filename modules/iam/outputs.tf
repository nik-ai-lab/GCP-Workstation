output "service_account_email" {
  description = "Email address of the dedicated workstation service account."
  value       = google_service_account.workstation.email
}

output "service_account_id" {
  description = "Fully qualified resource ID of the workstation service account."
  value       = google_service_account.workstation.id
}

output "service_account_member" {
  description = "IAM member string for the workstation service account."
  value       = google_service_account.workstation.member
}

output "assigned_sa_roles" {
  description = "Sorted list of project-level IAM roles assigned to the workstation service account."
  value       = sort(tolist(local.sa_roles))
}
