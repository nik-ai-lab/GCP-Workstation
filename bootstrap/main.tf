provider "google" {
  project = var.project_id
  region  = var.region
}

locals {
  bucket_name = coalesce(var.state_bucket_name, "${var.project_id}-tfstate")

  core_apis = [
    "compute.googleapis.com",
    "iap.googleapis.com",
    "iam.googleapis.com",
    "oslogin.googleapis.com",
    "logging.googleapis.com",
    "monitoring.googleapis.com",
    "cloudresourcemanager.googleapis.com",
  ]

  ai_apis = var.enable_ai_apis ? [
    "aiplatform.googleapis.com",
    "artifactregistry.googleapis.com",
  ] : []

  apis_to_enable = toset(concat(local.core_apis, local.ai_apis, var.additional_apis))
}

resource "google_project_service" "required" {
  for_each = local.apis_to_enable

  project            = var.project_id
  service            = each.value
  disable_on_destroy = false
}

resource "google_storage_bucket" "tfstate" {
  name                        = local.bucket_name
  project                     = var.project_id
  location                    = var.region
  storage_class               = "STANDARD"
  force_destroy               = var.force_destroy
  uniform_bucket_level_access = true
  public_access_prevention    = "enforced"

  versioning {
    enabled = true
  }

  lifecycle_rule {
    condition {
      days_since_noncurrent_time = var.state_retention_days
      with_state                 = "ARCHIVED"
    }
    action {
      type = "Delete"
    }
  }

  lifecycle_rule {
    condition {
      num_newer_versions = 10
      with_state         = "ARCHIVED"
    }
    action {
      type = "Delete"
    }
  }

  dynamic "encryption" {
    for_each = var.kms_key_name != null ? [var.kms_key_name] : []
    content {
      default_kms_key_name = encryption.value
    }
  }

  labels = merge(var.labels, {
    managed_by = "terraform"
  })

  depends_on = [google_project_service.required]
}
