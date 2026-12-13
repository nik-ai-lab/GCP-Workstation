mock_provider "google" {}

variables {
  project_id  = "test-project-123"
  region      = "us-central1"
  name_prefix = "ws-test"
}

run "greenfield_network_creates_vpc_nat_and_iap_firewall" {
  command = plan

  module {
    source = "./modules/network"
  }

  variables {
    create_network = true
    subnet_cidr    = "10.50.0.0/24"
  }

  assert {
    condition     = length(google_compute_network.this) == 1
    error_message = "Expected VPC network to be created when create_network is true."
  }

  assert {
    condition     = google_compute_subnetwork.this[0].private_ip_google_access == true
    error_message = "Expected Private Google Access to be enabled on the subnet."
  }

  assert {
    condition     = length(google_compute_router_nat.this) == 1
    error_message = "Expected Cloud NAT to be created when create_network is true."
  }

  assert {
    condition     = tolist(google_compute_firewall.allow_iap[0].source_ranges) == ["35.235.240.0/20"]
    error_message = "IAP firewall rule must allow ingress strictly from 35.235.240.0/20."
  }

  assert {
    condition     = length(google_compute_firewall.deny_all_ingress) == 1
    error_message = "Expected catch-all deny ingress rule when create_network is true."
  }
}

run "brownfield_network_skips_vpc_and_nat_creation" {
  command = plan

  module {
    source = "./modules/network"
  }

  variables {
    create_network                = false
    existing_network_self_link    = "projects/shared-host/global/networks/shared-vpc"
    existing_subnetwork_self_link = "projects/shared-host/regions/us-central1/subnetworks/shared-subnet"
  }

  assert {
    condition     = length(google_compute_network.this) == 0
    error_message = "Expected zero created VPCs when create_network is false."
  }

  assert {
    condition     = length(google_compute_router_nat.this) == 0
    error_message = "Expected zero created Cloud NATs when create_network is false."
  }

  assert {
    condition     = output.subnetwork_self_link == "projects/shared-host/regions/us-central1/subnetworks/shared-subnet"
    error_message = "Expected output subnetwork_self_link to match existing_subnetwork_self_link."
  }
}

run "brownfield_without_existing_links_fails" {
  command = plan

  module {
    source = "./modules/network"
  }

  variables {
    create_network = false
  }

  expect_failures = [
    terraform_data.existing_network_validation,
  ]
}

run "greenfield_network_without_cloud_nat" {
  command = plan

  module {
    source = "./modules/network"
  }

  variables {
    create_network   = true
    enable_cloud_nat = false
    subnet_cidr      = "10.40.0.0/24"
  }

  assert {
    condition     = length(google_compute_network.this) == 1 && length(google_compute_subnetwork.this) == 1
    error_message = "Expected VPC and subnet to be created when enable_cloud_nat is false."
  }

  assert {
    condition     = length(google_compute_router.this) == 0 && length(google_compute_router_nat.this) == 0
    error_message = "Expected zero Cloud Router and Cloud NAT resources when enable_cloud_nat is false."
  }

  assert {
    condition     = output.nat_router_name == null
    error_message = "Expected nat_router_name output to be null when enable_cloud_nat is false."
  }
}
