provider "google" {
  project = var.project_id
  region  = var.region
}

locals {
  environment  = "ai"
  network_tags = ["iap-workstation-${local.environment}"]
}

module "network" {
  source = "../../modules/network"

  project_id                    = var.project_id
  region                        = var.region
  name_prefix                   = var.name_prefix
  create_network                = var.create_network
  subnet_cidr                   = var.subnet_cidr
  existing_network_self_link    = var.existing_network_self_link
  existing_subnetwork_self_link = var.existing_subnetwork_self_link
  iap_allowed_ports             = var.iap_allowed_ports
  target_tags                   = local.network_tags
}

module "iam" {
  source = "../../modules/iam"

  project_id                    = var.project_id
  service_account_id            = "${var.name_prefix}-sa"
  service_account_display_name  = "AI Workstation Service Account"
  workstation_users             = var.workstation_users
  enable_artifact_registry_read = var.enable_artifact_registry_read
  enable_ai_platform_access     = var.enable_ai_platform_access
  gcs_read_buckets              = var.gcs_read_buckets
}

module "finops" {
  source = "../../modules/finops"

  project_id        = var.project_id
  region            = var.region
  policy_name       = "${var.name_prefix}-schedule"
  vm_stop_schedule  = var.vm_stop_schedule
  vm_start_schedule = var.vm_start_schedule
  time_zone         = var.time_zone
}

module "workstation" {
  source = "../../modules/workstation"

  project_id                 = var.project_id
  zone                       = var.zone
  name                       = var.name_prefix
  environment                = local.environment
  owner                      = var.owner
  cost_center                = var.cost_center
  workload_profile           = var.workload_profile
  machine_type_override      = var.machine_type_override
  boot_disk_size_gb_override = var.boot_disk_size_gb_override
  boot_image_override        = var.boot_image_override
  subnetwork_self_link       = module.network.subnetwork_self_link
  network_tags               = local.network_tags
  service_account_email      = module.iam.service_account_email
  use_spot                   = var.use_spot
  deletion_protection        = var.deletion_protection
  resource_policy_self_link  = module.finops.resource_policy_self_link
  idle_timeout_minutes       = var.idle_timeout_minutes
  idle_gpu_threshold_percent = var.idle_gpu_threshold_percent
  install_ai_tools           = var.install_ai_tools
}
