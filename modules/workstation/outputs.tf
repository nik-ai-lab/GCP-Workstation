output "instance_id" {
  description = "GCP resource ID of the workstation instance."
  value       = google_compute_instance.this.id
}

output "instance_self_link" {
  description = "Self link of the workstation instance."
  value       = google_compute_instance.this.self_link
}

output "instance_name" {
  description = "Name of the workstation instance."
  value       = google_compute_instance.this.name
}

output "zone" {
  description = "GCP zone of the workstation instance."
  value       = google_compute_instance.this.zone
}

output "machine_type" {
  description = "Resolved GCE machine type of the workstation."
  value       = google_compute_instance.this.machine_type
}

output "internal_ip" {
  description = "Private VPC IP address of the workstation."
  value       = google_compute_instance.this.network_interface[0].network_ip
}

output "iap_ssh_command" {
  description = "Ready-to-run gcloud command to SSH into the workstation via IAP."
  value       = "gcloud compute ssh ${google_compute_instance.this.name} --zone=${google_compute_instance.this.zone} --project=${var.project_id} --tunnel-through-iap"
}

output "start_command" {
  description = "Ready-to-run gcloud command to start the workstation if stopped."
  value       = "gcloud compute instances start ${google_compute_instance.this.name} --zone=${google_compute_instance.this.zone} --project=${var.project_id}"
}

output "stop_command" {
  description = "Ready-to-run gcloud command to stop the workstation."
  value       = "gcloud compute instances stop ${google_compute_instance.this.name} --zone=${google_compute_instance.this.zone} --project=${var.project_id}"
}
