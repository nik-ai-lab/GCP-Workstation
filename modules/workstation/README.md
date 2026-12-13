# Module: `workstation`

Provisions a hardened, zero-public-IP GCE workstation VM with selectable CPU/GPU profiles, Spot support (`STOP` termination action), Shielded VM, OS Login, and a `cloud-init` + `systemd` idle auto-shutdown watchdog.

## Workload Profiles

| Profile | Machine Type | Accelerator | Default Disk | On Host Maintenance | Secure Boot Default |
|---|---|---|---|---|---|
| `free-tier` | `e2-micro` | None | 30 GB `pd-standard` | `MIGRATE` (or `TERMINATE` if Spot) | `true` |
| `cpu-light` | `e2-standard-2` | None | 50 GB `pd-balanced` | `MIGRATE` (or `TERMINATE` if Spot) | `true` |
| `cpu-dev` | `e2-standard-4` | None | 100 GB `pd-balanced` | `MIGRATE` (or `TERMINATE` if Spot) | `true` |
| `ai-l4` | `g2-standard-4` | 1x `nvidia-l4` | 150 GB `pd-balanced` | `TERMINATE` | `false` |
| `ai-t4` | `n1-standard-4` | 1x `nvidia-tesla-t4` | 150 GB `pd-balanced` | `TERMINATE` | `false` |

## Idle Auto-Shutdown Behavior

When `idle_timeout_minutes > 0`, `cloud-init` installs `/usr/local/bin/workstation-idle-shutdown.sh` and runs it every 5 minutes via `workstation-idle-shutdown.timer`. The VM stays running if **any** of the following hold:
1. `/var/run/workstation-keepalive` exists.
2. System uptime is less than `idle_grace_period_minutes`.
3. Active interactive logins (`who`) or active `sshd` user sessions exist.
4. CPU utilization is `>= idle_cpu_threshold_percent`.
5. `nvidia-smi` reports GPU utilization `>= idle_gpu_threshold_percent`.

## Outputs

| Name | Description |
|---|---|
| `instance_id` | GCE instance resource ID |
| `instance_self_link` | GCE instance self link |
| `instance_name` | GCE instance name |
| `zone` | GCE zone |
| `machine_type` | Resolved GCE machine type |
| `internal_ip` | Private VPC IP address |
| `iap_ssh_command` | Ready-to-run `gcloud compute ssh ... --tunnel-through-iap` command |
| `start_command` | Ready-to-run `gcloud compute instances start` command |
| `stop_command` | Ready-to-run `gcloud compute instances stop` command |
