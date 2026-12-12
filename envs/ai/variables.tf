variable "project_id" {
  description = "The GCP project ID for the AI/ML workstation."
  type        = string
}

variable "region" {
  description = "The GCP region for network and FinOps policy resources."
  type        = string
  default     = "us-central1"
}

variable "zone" {
  description = "The GCP zone for the GPU workstation VM (verify L4/T4 availability in the chosen zone)."
  type        = string
  default     = "us-central1-a"
}

variable "name_prefix" {
  description = "Naming prefix for all resources in the AI environment."
  type        = string
  default     = "ws-ai"
}

variable "owner" {
  description = "Owner label value for FinOps cost tracking."
  type        = string
  default     = "ml-engineer"
}

variable "cost_center" {
  description = "Cost center label value."
  type        = string
  default     = "ai-rnd"
}

variable "workstation_users" {
  description = "List of IAM members granted IAP + OS Login access to the AI workstation."
  type        = list(string)
  default     = []
}

variable "workload_profile" {
  description = "Hardware profile for the AI workstation ('ai-l4' or 'ai-t4' recommended)."
  type        = string
  default     = "ai-l4"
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

variable "boot_image_override" {
  description = "Optional OS image override (e.g. a Google Deep Learning VM image family)."
  type        = string
  default     = null
}

variable "use_spot" {
  description = "Whether to provision the AI GPU workstation as a Spot VM."
  type        = bool
  default     = true
}

variable "create_network" {
  description = "Whether to create a dedicated VPC/subnet/Cloud NAT for AI."
  type        = bool
  default     = true
}

variable "subnet_cidr" {
  description = "CIDR block for the AI private subnet when create_network is true."
  type        = string
  default     = "10.20.0.0/24"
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
  description = "TCP ports allowed through IAP (e.g. ['22', '8888'] for SSH + Jupyter)."
  type        = list(string)
  default     = ["22"]
}

variable "idle_timeout_minutes" {
  description = "Minutes of inactivity (SSH + CPU + GPU) before OS-level idle auto-shutdown powers off the VM."
  type        = number
  default     = 45
}

variable "idle_gpu_threshold_percent" {
  description = "GPU utilization percentage threshold below which GPU is considered idle."
  type        = number
  default     = 5
}

variable "vm_stop_schedule" {
  description = "Cron schedule for nightly GCE Instance Schedule stop."
  type        = string
  default     = "0 22 * * *"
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

variable "enable_ai_platform_access" {
  description = "Grant the workstation SA Vertex AI access."
  type        = bool
  default     = true
}

variable "gcs_read_buckets" {
  description = "Optional GCS dataset/model buckets the AI workstation SA can read."
  type        = list(string)
  default     = []
}

variable "install_ai_tools" {
  description = "Install Python AI/ML tooling during cloud-init."
  type        = bool
  default     = true
}

variable "deletion_protection" {
  description = "Enable deletion protection on the AI workstation instance."
  type        = bool
  default     = false
}
