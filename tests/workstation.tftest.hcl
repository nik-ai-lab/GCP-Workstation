mock_provider "google" {}

variables {
  project_id            = "test-project-123"
  zone                  = "us-central1-a"
  name                  = "ws-test"
  environment           = "dev"
  owner                 = "alice"
  subnetwork_self_link  = "projects/test-project-123/regions/us-central1/subnetworks/ws-test-subnet"
  service_account_email = "ws-test-sa@test-project-123.iam.gserviceaccount.com"
}

run "cpu_spot_workstation_hardening_and_idle_watchdog" {
  command = plan

  module {
    source = "./modules/workstation"
  }

  variables {
    workload_profile     = "cpu-light"
    use_spot             = true
    idle_timeout_minutes = 30
  }

  assert {
    condition     = google_compute_instance.this.machine_type == "e2-standard-2"
    error_message = "Expected cpu-light profile to resolve to e2-standard-2."
  }

  assert {
    condition     = length(google_compute_instance.this.network_interface[0].access_config) == 0
    error_message = "Workstation must not have an external IP (access_config must be empty)."
  }

  assert {
    condition     = google_compute_instance.this.scheduling[0].provisioning_model == "SPOT" && google_compute_instance.this.scheduling[0].instance_termination_action == "STOP"
    error_message = "Spot VM must use SPOT provisioning_model and STOP termination action."
  }

  assert {
    condition     = google_compute_instance.this.metadata["enable-oslogin"] == "TRUE" && upper(google_compute_instance.this.metadata["block-project-ssh-keys"]) == "TRUE" && google_compute_instance.this.metadata["serial-port-enable"] == "FALSE"
    error_message = "Expected OS Login enabled, project SSH keys blocked, and serial port disabled."
  }

  assert {
    condition     = google_compute_instance.this.shielded_instance_config[0].enable_vtpm == true && google_compute_instance.this.shielded_instance_config[0].enable_integrity_monitoring == true && google_compute_instance.this.shielded_instance_config[0].enable_secure_boot == true
    error_message = "Expected Shielded VM protections enabled for CPU workstation."
  }

  assert {
    condition     = strcontains(google_compute_instance.this.metadata["user-data"], "IDLE_TIMEOUT_MINUTES=30")
    error_message = "Expected cloud-init user-data to render idle-shutdown script with IDLE_TIMEOUT_MINUTES=30."
  }
}

run "ai_l4_gpu_workstation_configuration" {
  command = plan

  module {
    source = "./modules/workstation"
  }

  variables {
    environment          = "ai"
    workload_profile     = "ai-l4"
    use_spot             = true
    idle_timeout_minutes = 45
    install_ai_tools     = true
  }

  assert {
    condition     = google_compute_instance.this.machine_type == "g2-standard-4"
    error_message = "Expected ai-l4 profile to resolve to g2-standard-4."
  }

  assert {
    condition     = length(google_compute_instance.this.guest_accelerator) == 1 && google_compute_instance.this.guest_accelerator[0].type == "nvidia-l4"
    error_message = "Expected nvidia-l4 guest_accelerator for ai-l4 profile."
  }

  assert {
    condition     = google_compute_instance.this.scheduling[0].on_host_maintenance == "TERMINATE"
    error_message = "GPU VM must set on_host_maintenance to TERMINATE."
  }

  assert {
    condition     = google_compute_instance.this.shielded_instance_config[0].enable_secure_boot == false
    error_message = "Expected secure boot to default false for GPU profiles to allow NVIDIA drivers."
  }

  assert {
    condition     = strcontains(google_compute_instance.this.metadata["user-data"], "IDLE_TIMEOUT_MINUTES=45")
    error_message = "Expected cloud-init user-data to render idle-shutdown script with IDLE_TIMEOUT_MINUTES=45."
  }
}

run "invalid_idle_timeout_rejected" {
  command = plan

  module {
    source = "./modules/workstation"
  }

  variables {
    idle_timeout_minutes = 3
  }

  expect_failures = [
    var.idle_timeout_minutes,
  ]
}

run "free_tier_workstation_configuration" {
  command = plan

  module {
    source = "./modules/workstation"
  }

  variables {
    environment           = "free"
    workload_profile      = "free-tier"
    use_spot              = false
    idle_timeout_minutes  = 0
    install_base_packages = false
  }

  assert {
    condition     = google_compute_instance.this.machine_type == "e2-micro"
    error_message = "Expected free-tier profile to resolve to e2-micro."
  }

  assert {
    condition     = google_compute_instance.this.boot_disk[0].initialize_params[0].type == "pd-standard" && google_compute_instance.this.boot_disk[0].initialize_params[0].size == 30
    error_message = "Expected free-tier profile to use 30 GB pd-standard boot disk."
  }

  assert {
    condition     = google_compute_instance.this.scheduling[0].provisioning_model == "STANDARD" && google_compute_instance.this.scheduling[0].preemptible == false
    error_message = "Expected free-tier VM to use STANDARD non-preemptible scheduling."
  }

  assert {
    condition     = length(google_compute_instance.this.network_interface[0].access_config) == 0
    error_message = "Free-tier workstation must not have an external IP."
  }

  assert {
    condition     = strcontains(google_compute_instance.this.metadata["user-data"], "package_update: false")
    error_message = "Expected cloud-init user-data to skip apt package updates when install_base_packages is false."
  }
}
