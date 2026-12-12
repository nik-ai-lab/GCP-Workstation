provider "google" {
  project = var.project_id
  region  = var.region
}

locals {
  environment  = "prod"
  network_tags = ["iap-workstation-${local.environment}"]
}

module "network" {
  source = "../../modules/network"

  project_id                    = var.project_id
  network_project_id            = var.network_project_id
  region                        = var.region
  name_prefix                   = var.name_prefix
  create_network                = var.create_network
  create_firewall_rules         = var.create_firewall_rules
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
  service_account_display_name  = "Prod Workstation Service Account"
  workstation_users             = var.workstation_users
  grant_sudo                    = var.grant_sudo
  enable_artifact_registry_read = var.enable_artifact_registry_read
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
  boot_disk_auto_delete      = var.boot_disk_auto_delete
  kms_key_self_link          = var.kms_key_self_link
  subnetwork_self_link       = module.network.subnetwork_self_link
  network_tags               = local.network_tags
  service_account_email      = module.iam.service_account_email
  use_spot                   = var.use_spot
  deletion_protection        = var.deletion_protection
  resource_policy_self_link  = module.finops.resource_policy_self_link
  idle_timeout_minutes       = var.idle_timeout_minutes
}
