variable "project_id" {
  description = "The GCP project ID where the instance schedule resource policy will be created."
  type        = string
}

variable "region" {
  description = "The GCP region for the instance schedule resource policy (must match the VM region)."
  type        = string
}

variable "policy_name" {
  description = "Name of the GCE Instance Schedule resource policy."
  type        = string

  validation {
    condition     = can(regex("^[a-z][a-z0-9-]{1,61}[a-z0-9]$", var.policy_name))
    error_message = "policy_name must start with a lowercase letter and contain only lowercase letters, digits, and hyphens (3-63 chars)."
  }
}

variable "description" {
  description = "Description for the GCE Instance Schedule resource policy."
  type        = string
  default     = "FinOps automated start/stop schedule for GCP workstation"
}

variable "enable_schedule" {
  description = "Whether to create the GCE Instance Schedule resource policy."
  type        = bool
  default     = true
}

variable "vm_stop_schedule" {
  description = "5-field cron expression for automatically stopping the VM (e.g., '0 20 * * *'). Set null to disable."
  type        = string
  default     = "0 20 * * *"

  validation {
    condition     = var.vm_stop_schedule == null || can(regex("^(\\*|[0-9,\\-\\*/]+)\\s+(\\*|[0-9,\\-\\*/]+)\\s+(\\*|[0-9,\\-\\*/]+)\\s+(\\*|[0-9,\\-\\*/]+)\\s+(\\*|[0-9,\\-\\*/]+)$", var.vm_stop_schedule))
    error_message = "vm_stop_schedule must be null or a valid 5-field cron expression (e.g. '0 20 * * *')."
  }
}

variable "vm_start_schedule" {
  description = "Optional 5-field cron expression for automatically starting the VM. Defaults to null so unused VMs stay off."
  type        = string
  default     = null

  validation {
    condition     = var.vm_start_schedule == null || can(regex("^(\\*|[0-9,\\-\\*/]+)\\s+(\\*|[0-9,\\-\\*/]+)\\s+(\\*|[0-9,\\-\\*/]+)\\s+(\\*|[0-9,\\-\\*/]+)\\s+(\\*|[0-9,\\-\\*/]+)$", var.vm_start_schedule))
    error_message = "vm_start_schedule must be null or a valid 5-field cron expression (e.g. '0 8 * * 1-5')."
  }
}

variable "time_zone" {
  description = "IANA time zone name used to evaluate the cron schedule (e.g. 'UTC', 'Australia/Sydney', 'America/New_York')."
  type        = string
  default     = "UTC"

  validation {
    condition     = length(trimspace(var.time_zone)) > 0
    error_message = "time_zone must be a non-empty IANA time zone string."
  }
}

variable "start_time" {
  description = "Optional RFC3339 timestamp after which the schedule takes effect."
  type        = string
  default     = null
}

variable "expiration_time" {
  description = "Optional RFC3339 timestamp after which the schedule expires."
  type        = string
  default     = null
}

variable "grant_compute_agent_schedule_role" {
  description = "When true, grants roles/compute.instanceAdmin.v1 to the Compute Engine Service Agent so GCE can execute scheduled start/stop actions."
  type        = bool
  default     = false
}
