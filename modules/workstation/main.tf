resource "google_compute_instance" "this" {
  name                      = var.name
  project                   = var.project_id
  zone                      = var.zone
  machine_type              = local.machine_type
  tags                      = var.network_tags
  labels                    = local.merged_labels
  deletion_protection       = var.deletion_protection
  allow_stopping_for_update = var.allow_stopping_for_update
  resource_policies         = var.resource_policy_self_link != null ? [var.resource_policy_self_link] : []

  boot_disk {
    auto_delete       = var.boot_disk_auto_delete
    kms_key_self_link = var.kms_key_self_link

    initialize_params {
      image = local.boot_image
      type  = local.boot_disk_type
      size  = local.boot_disk_size_gb
    }
  }

  # Zero public IP: no access_config block; all SSH/tunnel traffic uses GCP IAP.
  network_interface {
    subnetwork = var.subnetwork_self_link
  }

  dynamic "guest_accelerator" {
    for_each = local.guest_accelerator != null ? [local.guest_accelerator] : []
    content {
      type  = guest_accelerator.value.type
      count = guest_accelerator.value.count
    }
  }

  scheduling {
    provisioning_model          = var.use_spot ? "SPOT" : "STANDARD"
    preemptible                 = var.use_spot
    automatic_restart           = local.automatic_restart
    on_host_maintenance         = local.on_host_maintenance
    instance_termination_action = var.use_spot ? "STOP" : null
  }

  shielded_instance_config {
    enable_secure_boot          = local.enable_secure_boot
    enable_vtpm                 = true
    enable_integrity_monitoring = true
  }

  service_account {
    email  = var.service_account_email
    scopes = ["https://www.googleapis.com/auth/cloud-platform"]
  }

  metadata = {
    enable-oslogin         = "TRUE"
    block-project-ssh-keys = true
    serial-port-enable     = "FALSE"
    user-data              = local.cloud_init_user_data
  }

  lifecycle {
    ignore_changes = [
      metadata["ssh-keys"],
    ]
  }
}
