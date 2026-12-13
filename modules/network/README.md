# Module: `network`

Provisions either a self-contained private VPC (`create_network = true`) with Private Google Access and Cloud NAT, or attaches to an existing/Shared VPC (`create_network = false`), while enforcing IAP-only TCP ingress (`35.235.240.0/20`).

## Usage

```hcl
module "network" {
  source = "../../modules/network"

  project_id        = var.project_id
  region            = var.region
  name_prefix       = "ws-dev"
  create_network    = true
  subnet_cidr       = "10.10.0.0/24"
  iap_allowed_ports = ["22"]
  target_tags       = ["iap-workstation-dev"]
}
```

## Inputs

| Name | Description | Type | Default | Required |
|---|---|---|---|---|
| `project_id` | GCP project ID for workstation resources | `string` | — | yes |
| `region` | GCP region for subnetwork and Cloud NAT | `string` | — | yes |
| `name_prefix` | Prefix for created resource names | `string` | — | yes |
| `network_project_id` | Optional Shared VPC host project ID | `string` | `null` | no |
| `create_network` | Create VPC, subnet, and optional Cloud Router / Cloud NAT | `bool` | `true` | no |
| `enable_cloud_nat` | Create Cloud Router and Cloud NAT when `create_network = true` | `bool` | `true` | no |
| `subnet_cidr` | IPv4 CIDR block for created subnet | `string` | `"10.10.0.0/24"` | no |
| `enable_flow_logs` | Enable VPC Flow Logs on created subnet | `bool` | `true` | no |
| `flow_logs_sampling` | Flow log sampling rate (`0.0`–`1.0`) | `number` | `0.5` | no |
| `existing_network_self_link` | Existing VPC self link when `create_network = false` | `string` | `null` | no |
| `existing_subnetwork_self_link` | Existing subnet self link when `create_network = false` | `string` | `null` | no |
| `create_firewall_rules` | Create IAP ingress firewall rule | `bool` | `true` | no |
| `create_deny_all_ingress` | Create low-priority catch-all deny ingress rule | `bool` | `true` | no |
| `iap_allowed_ports` | TCP ports allowed from IAP `35.235.240.0/20` | `list(string)` | `["22"]` | no |
| `target_tags` | Network tags targeted by IAP firewall rule | `list(string)` | `["iap-workstation"]` | no |
| `target_service_accounts` | Optional service account emails targeted instead of tags | `list(string)` | `[]` | no |

## Outputs

| Name | Description |
|---|---|
| `network_self_link` | Self link of the active VPC network |
| `subnetwork_self_link` | Self link of the active subnetwork |
| `network_name` | Name of created VPC (`null` if brownfield) |
| `subnetwork_name` | Name of created subnet (`null` if brownfield) |
| `nat_router_name` | Name of Cloud Router (`null` if Cloud NAT disabled) |
| `iap_firewall_rule_name` | Name of IAP firewall rule (`null` if disabled) |
| `target_tags` | Network tags configured for IAP targeting |
