variable "project_id" {
  description = "The GCP project ID where the Terraform state bucket and APIs will be bootstrapped."
  type        = string

  validation {
    condition     = can(regex("^[a-z][a-z0-9-]{4,28}[a-z0-9]$", var.project_id))
    error_message = "project_id must be a valid GCP project ID (6-30 lowercase letters, digits, or hyphens)."
  }
}

variable "region" {
  description = "The GCP region for the Terraform remote state GCS bucket."
  type        = string
  default     = "us-central1"
}

variable "state_bucket_name" {
  description = "Globally unique name for the GCS bucket storing Terraform state. Defaults to '<project_id>-tfstate' if null."
  type        = string
  default     = null

  validation {
    condition     = var.state_bucket_name == null || can(regex("^[a-z0-9][a-z0-9._-]{1,61}[a-z0-9]$", var.state_bucket_name))
    error_message = "state_bucket_name must be a valid GCS bucket name (3-63 lowercase letters, digits, hyphens, underscores, or dots)."
  }
}

variable "force_destroy" {
  description = "Whether to allow deleting the state bucket even when non-empty. Keep false in production."
  type        = bool
  default     = false
}

variable "state_retention_days" {
  description = "Number of days to retain noncurrent state object versions before deletion."
  type        = number
  default     = 90

  validation {
    condition     = var.state_retention_days >= 1 && floor(var.state_retention_days) == var.state_retention_days
    error_message = "state_retention_days must be a positive integer."
  }
}

variable "kms_key_name" {
  description = "Optional Cloud KMS key resource ID to encrypt the Terraform state bucket."
  type        = string
  default     = null
}

variable "enable_ai_apis" {
  description = "Whether to also enable Vertex AI and Artifact Registry APIs for AI/ML workstation workloads."
  type        = bool
  default     = true
}

variable "additional_apis" {
  description = "Optional list of additional GCP service APIs to enable in the project."
  type        = list(string)
  default     = []
}

variable "labels" {
  description = "Labels applied to the Terraform state GCS bucket."
  type        = map(string)
  default = {
    managed_by = "terraform"
    purpose    = "tfstate"
  }
}
