mock_provider "google" {}

variables {
  project_id         = "test-project-123"
  service_account_id = "ws-dev-sa"
  workstation_users  = ["user:alice@example.com"]
}

run "creates_dedicated_sa_with_minimal_roles_and_iap_oslogin" {
  command = plan

  module {
    source = "./modules/iam"
  }

  assert {
    condition     = google_service_account.workstation.account_id == "ws-dev-sa"
    error_message = "Expected dedicated service account ws-dev-sa to be created."
  }

  assert {
    condition     = contains(output.assigned_sa_roles, "roles/logging.logWriter") && contains(output.assigned_sa_roles, "roles/monitoring.metricWriter")
    error_message = "Expected logging.logWriter and monitoring.metricWriter on workstation SA."
  }

  assert {
    condition     = !contains(output.assigned_sa_roles, "roles/aiplatform.user")
    error_message = "Expected aiplatform.user to be omitted when enable_ai_platform_access is false."
  }

  assert {
    condition     = contains(keys(google_project_iam_member.user_roles), "user:alice@example.com|roles/iap.tunnelResourceAccessor")
    error_message = "Expected IAP tunnelResourceAccessor role for workstation user."
  }

  assert {
    condition     = contains(keys(google_project_iam_member.user_roles), "user:alice@example.com|roles/compute.osAdminLogin")
    error_message = "Expected compute.osAdminLogin when grant_sudo is true."
  }

  assert {
    condition     = contains(keys(google_service_account_iam_member.user_sa_act_as), "user:alice@example.com")
    error_message = "Expected iam.serviceAccountUser on the workstation SA for OS Login."
  }
}

run "ai_roles_and_non_sudo_mode" {
  command = plan

  module {
    source = "./modules/iam"
  }

  variables {
    grant_sudo                    = false
    allow_user_vm_lifecycle       = false
    enable_ai_platform_access     = true
    enable_artifact_registry_read = true
    gcs_read_buckets              = ["my-datasets-bucket"]
  }

  assert {
    condition     = contains(output.assigned_sa_roles, "roles/aiplatform.user") && contains(output.assigned_sa_roles, "roles/artifactregistry.reader")
    error_message = "Expected AI and Artifact Registry roles when toggles are enabled."
  }

  assert {
    condition     = contains(keys(google_project_iam_member.user_roles), "user:alice@example.com|roles/compute.osLogin")
    error_message = "Expected compute.osLogin when grant_sudo is false."
  }

  assert {
    condition     = contains(keys(google_project_iam_member.user_roles), "user:alice@example.com|roles/compute.viewer")
    error_message = "Expected compute.viewer when allow_user_vm_lifecycle is false."
  }

  assert {
    condition     = contains(keys(google_storage_bucket_iam_member.sa_gcs_read), "my-datasets-bucket")
    error_message = "Expected bucket-scoped storage.objectViewer binding."
  }
}

run "invalid_member_prefix_fails_validation" {
  command = plan

  module {
    source = "./modules/iam"
  }

  variables {
    workstation_users = ["alice@example.com"]
  }

  expect_failures = [
    var.workstation_users,
  ]
}
