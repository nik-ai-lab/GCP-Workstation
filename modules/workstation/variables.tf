variable "project_id" {
  description = "The GCP project ID where the workstation VM is deployed."
  type        = string
}

variable "zone" {
  description = "The GCP zone for the workstation VM (e.g. 'us-central1-a', 'australia-southeast1-b')."
  type        = string
}

variable "name" {
  description = "Name of the GCE workstation instance."
  type        = string

  validation {
    condition     = can(regex("^[a-z][a-z0-9-]{1,61}[a-z0-9]$", var.name))
    error_message = "name must be 3-63 characters, start with a lowercase letter, and contain only lowercase letters, digits, and hyphens."
  }
}

variable "environment" {
  description = "Environment label for the workstation (e.g. 'dev', 'ai', 'prod', 'free')."
  type        = string

  validation {
    condition     = contains(["dev", "ai", "prod", "staging", "sandbox", "free"], var.environment)
    error_message = "environment must be one of: dev, ai, prod, staging, sandbox, free."
  }
}

variable "owner" {
  description = "Owner identifier label (lowercase letters, digits, hyphens, underscores) for FinOps cost attribution."
  type        = string

  validation {
    condition     = can(regex("^[a-z0-9][a-z0-9_-]{0,62}$", var.owner))
    error_message = "owner label must conform to GCP label rules (lowercase letters, digits, hyphens, underscores, max 63 chars)."
  }
}

variable "cost_center" {
  description = "Cost center label for FinOps billing attribution."
  type        = string
  default     = "engineering"

  validation {
    condition     = can(regex("^[a-z0-9][a-z0-9_-]{0,62}$", var.cost_center))
    error_message = "cost_center label must conform to GCP label rules (lowercase letters, digits, hyphens, underscores)."
  }
}

variable "workload_profile" {
  description = "Predefined workstation hardware profile: 'free-tier', 'cpu-light', 'cpu-dev', 'ai-l4', or 'ai-t4'."
  type        = string
  default     = "cpu-light"

  validation {
    condition     = contains(["free-tier", "cpu-light", "cpu-dev", "ai-l4", "ai-t4"], var.workload_profile)
    error_message = "workload_profile must be one of: free-tier, cpu-light, cpu-dev, ai-l4, ai-t4."
  }
}

variable "machine_type_override" {
  description = "Optional GCE machine type override (e.g. 'e2-standard-8', 'g2-standard-8')."
  type        = string
  default     = null
}

variable "boot_disk_type_override" {
  description = "Optional boot disk type override ('pd-balanced', 'pd-ssd', 'pd-standard')."
  type        = string
  default     = null

  validation {
    condition     = var.boot_disk_type_override == null || contains(["pd-balanced", "pd-ssd", "pd-standard", "hyperdisk-balanced"], var.boot_disk_type_override)
    error_message = "boot_disk_type_override must be one of: pd-balanced, pd-ssd, pd-standard, hyperdisk-balanced."
  }
}

variable "boot_disk_size_gb_override" {
  description = "Optional boot disk size override in GB."
  type        = number
  default     = null

  validation {
    condition     = var.boot_disk_size_gb_override == null || (var.boot_disk_size_gb_override >= 20 && var.boot_disk_size_gb_override <= 65536)
    error_message = "boot_disk_size_gb_override must be between 20 and 65536 GB."
  }
}

variable "boot_disk_auto_delete" {
  description = "Whether the boot disk is deleted when the workstation instance is destroyed."
  type        = bool
  default     = true
}

variable "boot_image_override" {
  description = "Optional OS image self link or family (e.g. 'ubuntu-os-cloud/ubuntu-2404-lts-amd64')."
  type        = string
  default     = null
}

variable "kms_key_self_link" {
  description = "Optional Cloud KMS key self link for CMEK encryption of the boot disk."
  type        = string
  default     = null
}

variable "subnetwork_self_link" {
  description = "Self link of the private subnetwork to attach the workstation NIC to."
  type        = string
}

variable "network_tags" {
  description = "Network tags attached to the workstation instance (must match IAP firewall target_tags)."
  type        = list(string)
  default     = ["iap-workstation"]
}

variable "service_account_email" {
  description = "Email of the dedicated least-privilege service account attached to the workstation."
  type        = string
}

variable "use_spot" {
  description = "Provision the workstation as a Spot VM (up to 60-91% cheaper) with STOP termination action."
  type        = bool
  default     = true
}

variable "automatic_restart" {
  description = "Whether GCE should automatically restart a non-Spot VM after host maintenance or crash."
  type        = bool
  default     = true
}

variable "enable_secure_boot" {
  description = "Enable Shielded VM Secure Boot. Defaults to true for CPU profiles and false for GPU profiles unless explicitly set."
  type        = bool
  default     = null
}

variable "deletion_protection" {
  description = "Enable GCE deletion protection on the workstation instance."
  type        = bool
  default     = false
}

variable "allow_stopping_for_update" {
  description = "Allow Terraform to stop the instance temporarily to update machine type or service account."
  type        = bool
  default     = true
}

variable "resource_policy_self_link" {
  description = "Optional self link of a GCE Instance Schedule resource policy for automated stop/start."
  type        = string
  default     = null
}

variable "idle_timeout_minutes" {
  description = "Minutes of inactivity before OS-level idle watchdog powers off the VM. Set 0 to disable."
  type        = number
  default     = 30

  validation {
    condition     = var.idle_timeout_minutes == 0 || (var.idle_timeout_minutes >= 10 && floor(var.idle_timeout_minutes) == var.idle_timeout_minutes)
    error_message = "idle_timeout_minutes must be 0 (disabled) or an integer >= 10."
  }
}

variable "idle_grace_period_minutes" {
  description = "Minimum uptime in minutes after boot before the idle watchdog is allowed to power off the VM."
  type        = number
  default     = 15

  validation {
    condition     = var.idle_grace_period_minutes >= 5 && floor(var.idle_grace_period_minutes) == var.idle_grace_period_minutes
    error_message = "idle_grace_period_minutes must be an integer >= 5."
  }
}

variable "idle_cpu_threshold_percent" {
  description = "CPU utilization percentage threshold below which CPU is considered idle."
  type        = number
  default     = 10

  validation {
    condition     = var.idle_cpu_threshold_percent >= 1 && var.idle_cpu_threshold_percent <= 95
    error_message = "idle_cpu_threshold_percent must be between 1 and 95."
  }
}

variable "idle_gpu_threshold_percent" {
  description = "GPU utilization percentage threshold below which GPU is considered idle (checked when nvidia-smi is present)."
  type        = number
  default     = 5

  validation {
    condition     = var.idle_gpu_threshold_percent >= 1 && var.idle_gpu_threshold_percent <= 95
    error_message = "idle_gpu_threshold_percent must be between 1 and 95."
  }
}

variable "install_base_packages" {
  description = "Install baseline CLI and Docker packages during cloud-init (set false when outbound internet / Cloud NAT is disabled)."
  type        = bool
  default     = true
}

variable "install_ai_tools" {
  description = "Install Python AI/ML tooling and GPU diagnostics via cloud-init."
  type        = bool
  default     = false
}

variable "additional_packages" {
  description = "Extra apt packages to install during initial cloud-init provisioning."
  type        = list(string)
  default     = []
}

variable "extra_labels" {
  description = "Optional extra GCP labels merged with mandatory FinOps labels."
  type        = map(string)
  default     = {}
}
