variable "project_id" {
  description = "The GCP project ID for the dev workstation."
  type        = string
}

variable "region" {
  description = "The GCP region for network and FinOps policy resources."
  type        = string
  default     = "us-central1"
}

variable "zone" {
  description = "The GCP zone for the dev workstation VM."
  type        = string
  default     = "us-central1-a"
}

variable "name_prefix" {
  description = "Naming prefix for all resources in the dev environment."
  type        = string
  default     = "ws-dev"
}

variable "owner" {
  description = "Owner label value for FinOps cost tracking."
  type        = string
  default     = "developer"
}

variable "cost_center" {
  description = "Cost center label value."
  type        = string
  default     = "engineering"
}

variable "workstation_users" {
  description = "List of IAM members granted IAP + OS Login access to the dev workstation."
  type        = list(string)
  default     = []
}

variable "workload_profile" {
  description = "Hardware profile for the dev workstation."
  type        = string
  default     = "cpu-light"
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

variable "use_spot" {
  description = "Whether to provision the dev workstation as a Spot VM."
  type        = bool
  default     = true
}

variable "create_network" {
  description = "Whether to create a self-contained VPC/subnet/Cloud NAT for dev."
  type        = bool
  default     = true
}

variable "subnet_cidr" {
  description = "CIDR block for the dev private subnet when create_network is true."
  type        = string
  default     = "10.10.0.0/24"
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
  description = "Minutes of inactivity before OS-level idle auto-shutdown powers off the VM."
  type        = number
  default     = 30
}

variable "vm_stop_schedule" {
  description = "Cron schedule for nightly GCE Instance Schedule stop."
  type        = string
  default     = "0 20 * * *"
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
  default     = false
}

variable "enable_ai_platform_access" {
  description = "Grant the workstation SA Vertex AI access."
  type        = bool
  default     = false
}

variable "install_ai_tools" {
  description = "Install Python AI/ML tooling during cloud-init."
  type        = bool
  default     = false
}

variable "deletion_protection" {
  description = "Enable deletion protection on the workstation instance."
  type        = bool
  default     = false
}
