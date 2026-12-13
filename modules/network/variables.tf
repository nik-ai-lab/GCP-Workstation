variable "project_id" {
  description = "The GCP project ID where the workstation resources reside."
  type        = string
}

variable "network_project_id" {
  description = "Optional GCP host project ID for Shared VPC when create_network is false. Defaults to project_id."
  type        = string
  default     = null
}

variable "region" {
  description = "The GCP region for the subnetwork, Cloud Router, and Cloud NAT."
  type        = string
}

variable "name_prefix" {
  description = "Prefix applied to created network resource names."
  type        = string

  validation {
    condition     = can(regex("^[a-z][a-z0-9-]{1,40}[a-z0-9]$", var.name_prefix))
    error_message = "name_prefix must start with a lowercase letter and contain only lowercase letters, digits, and hyphens."
  }
}

variable "create_network" {
  description = "When true, creates a dedicated VPC, private subnet, and optional Cloud Router/Cloud NAT. When false, uses existing_network_self_link and existing_subnetwork_self_link."
  type        = bool
  default     = true
}

variable "enable_cloud_nat" {
  description = "When true (and create_network is true), creates a Cloud Router and Cloud NAT for outbound internet access. Set false to avoid Cloud NAT charges."
  type        = bool
  default     = true
}

variable "subnet_cidr" {
  description = "CIDR block for the created private subnetwork when create_network is true."
  type        = string
  default     = "10.10.0.0/24"

  validation {
    condition     = can(cidrhost(var.subnet_cidr, 0))
    error_message = "subnet_cidr must be a valid IPv4 CIDR block."
  }
}

variable "enable_flow_logs" {
  description = "Enable VPC Flow Logs on the created subnetwork."
  type        = bool
  default     = true
}

variable "flow_logs_sampling" {
  description = "Sampling rate (0.0 to 1.0) for VPC Flow Logs when enable_flow_logs is true."
  type        = number
  default     = 0.5

  validation {
    condition     = var.flow_logs_sampling >= 0 && var.flow_logs_sampling <= 1
    error_message = "flow_logs_sampling must be between 0.0 and 1.0."
  }
}

variable "existing_network_self_link" {
  description = "Self link or ID of an existing VPC network (required when create_network is false)."
  type        = string
  default     = null
}

variable "existing_subnetwork_self_link" {
  description = "Self link or ID of an existing subnetwork (required when create_network is false)."
  type        = string
  default     = null
}

variable "create_firewall_rules" {
  description = "Whether to create the IAP-only TCP ingress firewall rule on the target VPC."
  type        = bool
  default     = true
}

variable "create_deny_all_ingress" {
  description = "Whether to create a low-priority catch-all deny ingress rule when create_network is true."
  type        = bool
  default     = true
}

variable "iap_allowed_ports" {
  description = "List of TCP ports permitted from GCP Identity-Aware Proxy (35.235.240.0/20)."
  type        = list(string)
  default     = ["22"]

  validation {
    condition     = length(var.iap_allowed_ports) > 0 && alltrue([for p in var.iap_allowed_ports : can(regex("^[0-9]+(-[0-9]+)?$", p))])
    error_message = "iap_allowed_ports must contain valid TCP port numbers or ranges (e.g. '22', '8080', '8000-8010')."
  }
}

variable "target_tags" {
  description = "Network tags targeted by the IAP ingress firewall rule (used when target_service_accounts is empty)."
  type        = list(string)
  default     = ["iap-workstation"]

  validation {
    condition     = length(var.target_tags) > 0
    error_message = "target_tags must contain at least one network tag."
  }
}

variable "target_service_accounts" {
  description = "Optional list of service account emails targeted by the IAP firewall rule instead of target_tags."
  type        = list(string)
  default     = []
}
