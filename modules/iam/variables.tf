variable "project_id" {
  description = "The GCP project ID where IAM resources and bindings are created."
  type        = string
}

variable "service_account_id" {
  description = "Account ID (prefix before @) for the dedicated workstation service account."
  type        = string

  validation {
    condition     = can(regex("^[a-z][a-z0-9-]{4,28}[a-z0-9]$", var.service_account_id))
    error_message = "service_account_id must be 6-30 characters, start with a lowercase letter, and contain only lowercase letters, digits, and hyphens."
  }
}

variable "service_account_display_name" {
  description = "Human-readable display name for the workstation service account."
  type        = string
  default     = "GCP Workstation Service Account"
}

variable "workstation_users" {
  description = "List of IAM members (e.g. 'user:alice@example.com', 'group:devs@example.com') granted IAP + OS Login access."
  type        = list(string)
  default     = []

  validation {
    condition     = alltrue([for m in var.workstation_users : can(regex("^(user|group|serviceAccount):.+$", m))])
    error_message = "Each entry in workstation_users must start with 'user:', 'group:', or 'serviceAccount:'."
  }
}

variable "grant_sudo" {
  description = "When true, grants roles/compute.osAdminLogin (sudo access). When false, grants roles/compute.osLogin (non-sudo)."
  type        = bool
  default     = true
}

variable "allow_user_vm_lifecycle" {
  description = "When true, grants workstation_users roles/compute.instanceAdmin.v1 so they can start/stop/reset stopped workstations. When false, grants roles/compute.viewer."
  type        = bool
  default     = true
}

variable "enable_artifact_registry_read" {
  description = "Grant the workstation service account roles/artifactregistry.reader."
  type        = bool
  default     = false
}

variable "enable_ai_platform_access" {
  description = "Grant the workstation service account roles/aiplatform.user for Vertex AI workloads."
  type        = bool
  default     = false
}

variable "enable_gcs_read" {
  description = "Grant the workstation service account project-level roles/storage.objectViewer."
  type        = bool
  default     = false
}

variable "gcs_read_buckets" {
  description = "Optional list of specific GCS bucket names to grant the workstation service account roles/storage.objectViewer."
  type        = list(string)
  default     = []
}
