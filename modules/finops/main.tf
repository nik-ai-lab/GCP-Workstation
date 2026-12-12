data "google_project" "current" {
  count      = var.enable_schedule && var.grant_compute_agent_schedule_role ? 1 : 0
  project_id = var.project_id
}

resource "google_project_iam_member" "compute_agent_schedule" {
  count = var.enable_schedule && var.grant_compute_agent_schedule_role ? 1 : 0

  project = var.project_id
  role    = "roles/compute.instanceAdmin.v1"
  member  = "serviceAccount:service-${data.google_project.current[0].number}@compute-system.iam.gserviceaccount.com"
}

resource "google_compute_resource_policy" "instance_schedule" {
  count = var.enable_schedule ? 1 : 0

  name        = var.policy_name
  project     = var.project_id
  region      = var.region
  description = var.description

  instance_schedule_policy {
    time_zone       = var.time_zone
    start_time      = var.start_time
    expiration_time = var.expiration_time

    dynamic "vm_start_schedule" {
      for_each = var.vm_start_schedule != null ? [var.vm_start_schedule] : []
      content {
        schedule = vm_start_schedule.value
      }
    }

    dynamic "vm_stop_schedule" {
      for_each = var.vm_stop_schedule != null ? [var.vm_stop_schedule] : []
      content {
        schedule = vm_stop_schedule.value
      }
    }
  }

  lifecycle {
    precondition {
      condition     = var.vm_start_schedule != null || var.vm_stop_schedule != null
      error_message = "At least one of vm_start_schedule or vm_stop_schedule must be specified when enable_schedule is true."
    }
  }
}
