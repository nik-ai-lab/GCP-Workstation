# Module: `finops`

Creates a GCE Instance Schedule (`google_compute_resource_policy`) to stop (and optionally start) workstation VMs automatically on a cron schedule.

## Usage

```hcl
module "finops" {
  source = "../../modules/finops"

  project_id       = var.project_id
  region           = var.region
  policy_name      = "ws-dev-schedule"
  vm_stop_schedule = "0 20 * * *"
  time_zone        = "Australia/Sydney"
}
```

## Inputs

| Name | Description | Type | Default | Required |
|---|---|---|---|---|
| `project_id` | GCP project ID | `string` | — | yes |
| `region` | GCP region (must match VM region) | `string` | — | yes |
| `policy_name` | Name of the resource policy | `string` | — | yes |
| `description` | Policy description | `string` | `"FinOps automated start/stop schedule for GCP workstation"` | no |
| `enable_schedule` | Create the resource policy | `bool` | `true` | no |
| `vm_stop_schedule` | 5-field cron expression to stop VM (`null` to disable) | `string` | `"0 20 * * *"` | no |
| `vm_start_schedule` | Optional 5-field cron expression to start VM | `string` | `null` | no |
| `time_zone` | IANA time zone name | `string` | `"UTC"` | no |
| `start_time` | Optional RFC3339 effective start timestamp | `string` | `null` | no |
| `expiration_time` | Optional RFC3339 expiration timestamp | `string` | `null` | no |
| `grant_compute_agent_schedule_role` | Grant `roles/compute.instanceAdmin.v1` to the Compute Engine Service Agent | `bool` | `false` | no |

## Outputs

| Name | Description |
|---|---|
| `resource_policy_self_link` | Self link to attach to the workstation VM (`null` if disabled) |
| `resource_policy_id` | Resource ID (`null` if disabled) |
| `resource_policy_name` | Policy name (`null` if disabled) |
