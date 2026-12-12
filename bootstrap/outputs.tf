output "state_bucket_name" {
  description = "Name of the GCS bucket created for Terraform remote state."
  value       = google_storage_bucket.tfstate.name
}

output "state_bucket_url" {
  description = "GCS URL (gs://) of the Terraform state bucket."
  value       = google_storage_bucket.tfstate.url
}

output "enabled_apis" {
  description = "List of GCP APIs enabled by the bootstrap configuration."
  value       = sort(keys(google_project_service.required))
}
