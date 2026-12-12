# Module: `iam`

Creates a dedicated least-privilege service account for the workstation VM and grants authorized users IAP tunnel, OS Login, `iam.serviceAccountUser`, and optional VM start/stop permissions.

## Usage

```hcl
module "iam" {
  source = "../../modules/iam"

  project_id                    = var.project_id
  service_account_id            = "ws-ai-sa"
  workstation_users             = ["user:alice@example.com"]
  enable_ai_platform_access     = true
  enable_artifact_registry_read = true
}
```

## Inputs

| Name | Description | Type | Default | Required |
|---|---|---|---|---|
| `project_id` | GCP project ID | `string` | — | yes |
| `service_account_id` | Account ID (6–30 chars) for the workstation SA | `string` | — | yes |
| `service_account_display_name` | Display name for the workstation SA | `string` | `"GCP Workstation Service Account"` | no |
| `workstation_users` | IAM members (`user:`, `group:`, `serviceAccount:`) | `list(string)` | `[]` | no |
| `grant_sudo` | Grant `roles/compute.osAdminLogin` (`true`) or `roles/compute.osLogin` (`false`) | `bool` | `true` | no |
| `allow_user_vm_lifecycle` | Grant `roles/compute.instanceAdmin.v1` (`true`) or `roles/compute.viewer` (`false`) | `bool` | `true` | no |
| `enable_artifact_registry_read` | Grant `roles/artifactregistry.reader` to VM SA | `bool` | `false` | no |
| `enable_ai_platform_access` | Grant `roles/aiplatform.user` to VM SA | `bool` | `false` | no |
| `enable_gcs_read` | Grant project-level `roles/storage.objectViewer` to VM SA | `bool` | `false` | no |
| `gcs_read_buckets` | Specific GCS buckets granted `roles/storage.objectViewer` to VM SA | `list(string)` | `[]` | no |

## Outputs

| Name | Description |
|---|---|
| `service_account_email` | Email of the workstation service account |
| `service_account_id` | Resource ID of the workstation service account |
| `service_account_member` | IAM member string (`serviceAccount:...`) |
| `assigned_sa_roles` | Sorted list of project-level roles assigned to the VM SA |
