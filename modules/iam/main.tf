locals {
  base_sa_roles = [
    "roles/logging.logWriter",
    "roles/monitoring.metricWriter",
  ]

  optional_sa_roles = compact([
    var.enable_artifact_registry_read ? "roles/artifactregistry.reader" : "",
    var.enable_ai_platform_access ? "roles/aiplatform.user" : "",
    var.enable_gcs_read ? "roles/storage.objectViewer" : "",
  ])

  sa_roles = toset(concat(local.base_sa_roles, local.optional_sa_roles))

  os_login_role   = var.grant_sudo ? "roles/compute.osAdminLogin" : "roles/compute.osLogin"
  vm_control_role = var.allow_user_vm_lifecycle ? "roles/compute.instanceAdmin.v1" : "roles/compute.viewer"
  user_roles_list = ["roles/iap.tunnelResourceAccessor", local.os_login_role, local.vm_control_role]
  users_set       = toset(var.workstation_users)

  user_project_role_bindings = {
    for pair in setproduct(local.users_set, toset(local.user_roles_list)) :
    "${pair[0]}|${pair[1]}" => {
      member = pair[0]
      role   = pair[1]
    }
  }
}

resource "google_service_account" "workstation" {
  account_id   = var.service_account_id
  project      = var.project_id
  display_name = var.service_account_display_name
  description  = "Dedicated least-privilege service account for GCP workstation VM"
}

resource "google_project_iam_member" "sa_roles" {
  for_each = local.sa_roles

  project = var.project_id
  role    = each.value
  member  = google_service_account.workstation.member
}

resource "google_storage_bucket_iam_member" "sa_gcs_read" {
  for_each = toset(var.gcs_read_buckets)

  bucket = each.value
  role   = "roles/storage.objectViewer"
  member = google_service_account.workstation.member
}

resource "google_project_iam_member" "user_roles" {
  for_each = local.user_project_role_bindings

  project = var.project_id
  role    = each.value.role
  member  = each.value.member
}

# Required by GCP OS Login when connecting to a VM that has a custom service account attached.
resource "google_service_account_iam_member" "user_sa_act_as" {
  for_each = local.users_set

  service_account_id = google_service_account.workstation.name
  role               = "roles/iam.serviceAccountUser"
  member             = each.value
}
