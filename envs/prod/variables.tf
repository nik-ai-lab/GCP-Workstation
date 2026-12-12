variable "project_id" {
  description = "The GCP project ID for the prod workstation."
  type        = string
}

variable "network_project_id" {
  description = "Optional Shared VPC host project ID when create_network is false."
  type        = string
  default     = null
}

variable "region" {
  description = "The GCP region for network and FinOps policy resources."
  type        = string
  default     = "us-central1"
}

variable "zone" {
  description = "The GCP zone for the prod workstation VM."
  type        = string
  default     = "us-central1-a"
}

variable "name_prefix" {
  description = "Naming prefix for all resources in the prod environment."
  type        = string
  default     = "ws-prod"
}

variable "owner" {
  description = "Owner label value for FinOps cost tracking."
  type        = string
  default     = "platform"
}

variable "cost_center" {
  description = "Cost center label value."
  type        = string
  default     = "engineering"
}

variable "workstation_users" {
  description = "List of IAM members granted IAP + OS Login access to the prod workstation."
  type        = list(string)
  default     = []
}

variable "grant_sudo" {
  description = "Whether workstation_users receive osAdminLogin (sudo) or osLogin (non-sudo)."
  type        = bool
  default     = true
}

variable "workload_profile" {
  description = "Hardware profile for the prod workstation."
  type        = string
  default     = "cpu-dev"
}

variable "machine_type_override" {
  description = "Optional GCE machine type override."
  type        = string
  default     = null
}

variable "boot_disk_size_gb_override" {
  description = "Optional boot disk size override in GB."
  type        = number
  default     = null
}

variable "boot_disk_auto_delete" {
  description = "Whether to delete the boot disk if the instance is destroyed (defaults false in prod)."
  type        = bool
  default     = false
}

variable "kms_key_self_link" {
  description = "Optional Cloud KMS key self link for CMEK disk encryption."
  type        = string
  default     = null
}

variable "use_spot" {
  description = "Whether to provision the prod workstation as a Spot VM (defaults false for persistence)."
  type        = bool
  default     = false
}

variable "create_network" {
  description = "Whether to create a dedicated VPC/subnet/Cloud NAT, or attach to an existing/Shared VPC."
  type        = bool
  default     = true
}

variable "create_firewall_rules" {
  description = "Whether to create the IAP firewall rule (set false if Shared VPC host project manages firewall rules centrally)."
  type        = bool
  default     = true
}

variable "subnet_cidr" {
  description = "CIDR block for the prod private subnet when create_network is true."
  type        = string
  default     = "10.30.0.0/24"
}

variable "existing_network_self_link" {
  description = "Existing VPC self link when create_network is false."
  type        = string
  default     = null
}

variable "existing_subnetwork_self_link" {
  description = "Existing subnetwork self link when create_network is false."
  type        = string
  default     = null
}

variable "iap_allowed_ports" {
  description = "TCP ports allowed through IAP."
  type        = list(string)
  default     = ["22"]
}

variable "idle_timeout_minutes" {
  description = "Minutes of inactivity before OS-level idle auto-shutdown powers off the VM (0 to disable)."
  type        = number
  default     = 120
}

variable "vm_stop_schedule" {
  description = "Cron schedule for weeknight GCE Instance Schedule stop."
  type        = string
  default     = "0 21 * * 1-5"
}

variable "vm_start_schedule" {
  description = "Optional cron schedule to auto-start the VM."
  type        = string
  default     = null
}

variable "time_zone" {
  description = "IANA time zone for the FinOps schedule."
  type        = string
  default     = "UTC"
}

variable "enable_artifact_registry_read" {
  description = "Grant the workstation SA Artifact Registry read access."
  type        = bool
  default     = true
}

variable "deletion_protection" {
  description = "Enable GCE deletion protection on the prod workstation."
  type        = bool
  default     = true
}
