locals {
  profiles = {
    free-tier = {
      machine_type      = "e2-micro"
      boot_disk_type    = "pd-standard"
      boot_disk_size_gb = 30
      guest_accelerator = null
      is_gpu            = false
    }
    cpu-light = {
      machine_type      = "e2-standard-2"
      boot_disk_type    = "pd-balanced"
      boot_disk_size_gb = 50
      guest_accelerator = null
      is_gpu            = false
    }
    cpu-dev = {
      machine_type      = "e2-standard-4"
      boot_disk_type    = "pd-balanced"
      boot_disk_size_gb = 100
      guest_accelerator = null
      is_gpu            = false
    }
    ai-l4 = {
      machine_type      = "g2-standard-4"
      boot_disk_type    = "pd-balanced"
      boot_disk_size_gb = 150
      guest_accelerator = {
        type  = "nvidia-l4"
        count = 1
      }
      is_gpu = true
    }
    ai-t4 = {
      machine_type      = "n1-standard-4"
      boot_disk_type    = "pd-balanced"
      boot_disk_size_gb = 150
      guest_accelerator = {
        type  = "nvidia-tesla-t4"
        count = 1
      }
      is_gpu = true
    }
  }

  selected_profile    = local.profiles[var.workload_profile]
  machine_type        = coalesce(var.machine_type_override, local.selected_profile.machine_type)
  boot_disk_type      = coalesce(var.boot_disk_type_override, local.selected_profile.boot_disk_type)
  boot_disk_size_gb   = coalesce(var.boot_disk_size_gb_override, local.selected_profile.boot_disk_size_gb)
  is_gpu              = local.selected_profile.is_gpu
  guest_accelerator   = local.selected_profile.guest_accelerator
  enable_secure_boot  = coalesce(var.enable_secure_boot, !local.is_gpu)
  on_host_maintenance = (var.use_spot || local.is_gpu) ? "TERMINATE" : "MIGRATE"
  automatic_restart   = var.use_spot ? false : var.automatic_restart

  default_boot_image = local.is_gpu ? "ubuntu-os-cloud/ubuntu-2204-lts-amd64" : "ubuntu-os-cloud/ubuntu-2404-lts-amd64"
  boot_image         = coalesce(var.boot_image_override, local.default_boot_image)

  idle_shutdown_script = templatefile("${path.module}/templates/idle-shutdown.sh.tftpl", {
    idle_timeout_minutes       = var.idle_timeout_minutes
    grace_period_minutes       = var.idle_grace_period_minutes
    idle_cpu_threshold_percent = var.idle_cpu_threshold_percent
    idle_gpu_threshold_percent = var.idle_gpu_threshold_percent
  })

  cloud_init_user_data = templatefile("${path.module}/templates/cloud-init.yaml.tftpl", {
    workstation_name      = var.name
    environment           = var.environment
    is_gpu                = local.is_gpu
    install_base_packages = var.install_base_packages
    install_ai_tools      = var.install_ai_tools
    idle_timeout_minutes  = var.idle_timeout_minutes
    additional_packages   = var.additional_packages
    idle_shutdown_script  = local.idle_shutdown_script
  })

  required_labels = {
    environment = var.environment
    owner       = var.owner
    workload    = var.workload_profile
    managed_by  = "terraform"
    cost_center = var.cost_center
  }

  merged_labels = merge(var.extra_labels, local.required_labels)
}
