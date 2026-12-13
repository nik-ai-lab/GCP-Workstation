locals {
  iap_source_ranges = ["35.235.240.0/20"]
  network_project   = coalesce(var.network_project_id, var.project_id)

  network_self_link    = var.create_network ? google_compute_network.this[0].self_link : var.existing_network_self_link
  subnetwork_self_link = var.create_network ? google_compute_subnetwork.this[0].self_link : var.existing_subnetwork_self_link
}

resource "terraform_data" "existing_network_validation" {
  lifecycle {
    precondition {
      condition     = var.create_network || (var.existing_network_self_link != null && var.existing_subnetwork_self_link != null)
      error_message = "existing_network_self_link and existing_subnetwork_self_link must both be provided when create_network is false."
    }
  }
}

resource "google_compute_network" "this" {
  count = var.create_network ? 1 : 0

  name                    = "${var.name_prefix}-vpc"
  project                 = var.project_id
  auto_create_subnetworks = false
  routing_mode            = "REGIONAL"
  description             = "Private VPC for ${var.name_prefix} GCP workstation"
}

resource "google_compute_subnetwork" "this" {
  count = var.create_network ? 1 : 0

  name                     = "${var.name_prefix}-subnet"
  project                  = var.project_id
  region                   = var.region
  network                  = google_compute_network.this[0].id
  ip_cidr_range            = var.subnet_cidr
  private_ip_google_access = true
  description              = "Private subnet with Private Google Access for ${var.name_prefix}"

  dynamic "log_config" {
    for_each = var.enable_flow_logs ? [1] : []
    content {
      aggregation_interval = "INTERVAL_10_MIN"
      flow_sampling        = var.flow_logs_sampling
      metadata             = "INCLUDE_ALL_METADATA"
    }
  }
}

resource "google_compute_router" "this" {
  count = var.create_network && var.enable_cloud_nat ? 1 : 0

  name    = "${var.name_prefix}-router"
  project = var.project_id
  region  = var.region
  network = google_compute_network.this[0].id
}

resource "google_compute_router_nat" "this" {
  count = var.create_network && var.enable_cloud_nat ? 1 : 0

  name                               = "${var.name_prefix}-nat"
  project                            = var.project_id
  region                             = var.region
  router                             = google_compute_router.this[0].name
  nat_ip_allocate_option             = "AUTO_ONLY"
  source_subnetwork_ip_ranges_to_nat = "ALL_SUBNETWORKS_ALL_IP_RANGES"

  log_config {
    enable = true
    filter = "ERRORS_ONLY"
  }
}

resource "google_compute_firewall" "allow_iap" {
  count = var.create_firewall_rules ? 1 : 0

  name        = "${var.name_prefix}-allow-iap-ingress"
  project     = local.network_project
  network     = local.network_self_link
  direction   = "INGRESS"
  priority    = 1000
  description = "Allow TCP ingress strictly from GCP Identity-Aware Proxy (IAP)"

  source_ranges = local.iap_source_ranges

  allow {
    protocol = "tcp"
    ports    = var.iap_allowed_ports
  }

  target_tags             = length(var.target_service_accounts) == 0 ? var.target_tags : null
  target_service_accounts = length(var.target_service_accounts) > 0 ? var.target_service_accounts : null

  depends_on = [terraform_data.existing_network_validation]
}

resource "google_compute_firewall" "deny_all_ingress" {
  count = var.create_network && var.create_deny_all_ingress ? 1 : 0

  name          = "${var.name_prefix}-deny-all-ingress"
  project       = var.project_id
  network       = google_compute_network.this[0].self_link
  direction     = "INGRESS"
  priority      = 65534
  description   = "Defense-in-depth catch-all deny rule for ingress traffic"
  source_ranges = ["0.0.0.0/0"]

  deny {
    protocol = "all"
  }
}
