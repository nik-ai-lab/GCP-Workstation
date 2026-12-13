# GCP-Workstation

Modular, security-hardened, FinOps-optimized Terraform codebase to provision personal or team **Google Compute Engine (GCE) developer and AI/ML workstations** on Google Cloud Platform.

## Architecture Overview

- **Zero Public IP / IAP-Only Access**: Workstations have no external IP addresses. All SSH and IDE tunnels go through **Identity-Aware Proxy (IAP)** (`35.235.240.0/20`) with **OS Login** enforced (`enable-oslogin = "TRUE"`, `block-project-ssh-keys = "TRUE"`).
- **Greenfield or Brownfield Networking**: Toggle `create_network = true` (private VPC, private subnet with Private Google Access, Cloud Router + Cloud NAT) or `create_network = false` (attach to an existing VPC or Shared VPC).
- **Workload Profiles**:
  - `free-tier`: `e2-micro` (non-preemptible), 30 GB `pd-standard` (GCP Always Free eligible in `us-central1`, `us-west1`, `us-east1`)
  - `cpu-light`: `e2-standard-2`, 50 GB `pd-balanced` (general CLI / coding)
  - `cpu-dev`: `e2-standard-4`, 100 GB `pd-balanced` (containers / heavier builds)
  - `ai-l4`: `g2-standard-4` + 1x NVIDIA L4 GPU, 150 GB `pd-balanced`
  - `ai-t4`: `n1-standard-4` + 1x NVIDIA T4 GPU, 150 GB `pd-balanced`
- **Two-Layer FinOps Cost Control**:
  1. **OS-Level Idle Auto-Shutdown**: `systemd` timer runs every 5 minutes, checks active SSH/terminal sessions, CPU utilization, GPU utilization (`nvidia-smi`), boot grace period, and `/var/run/workstation-keepalive` before issuing `systemctl poweroff`.
  2. **GCE Instance Schedule (`google_compute_resource_policy`)**: Nightly stop schedule as a safety net (`vm_start_schedule` stays unset by default so idle VMs do not wake unnecessarily).
  3. **Spot VMs (`use_spot = true`)**: Enabled in `dev` and `ai` with `instance_termination_action = "STOP"` so boot disks and local state are preserved across preemptions.
- **VM Hardening**: Dedicated least-privilege service account per environment, Shielded VM (`vTPM` + integrity monitoring + Secure Boot), serial console disabled, optional CMEK (`kms_key_self_link`).

## Repository Structure

```text
GCP-Workstation/
├── .github/workflows/ci.yml   # fmt, validate, test, tflint, trivy
├── bootstrap/                 # One-time GCS state bucket + GCP API enablement
├── modules/
│   ├── network/               # VPC/subnet/Cloud NAT (or existing VPC) + IAP firewall
│   ├── iam/                   # Dedicated VM SA + IAP/OS Login user IAM bindings
│   ├── finops/                # GCE Instance Schedule resource policy
│   └── workstation/           # GCE VM, profiles, Spot, GPU, cloud-init idle watchdog
├── envs/
│   ├── dev/                   # cpu-light, Spot, 30m idle shutdown
│   ├── ai/                    # ai-l4 GPU, Spot, 45m GPU-aware idle shutdown
│   ├── prod/                  # cpu-dev, non-Spot, deletion protection, 120m idle
│   └── free/                  # free-tier e2-micro, non-Spot, 30 GB pd-standard, no Cloud NAT
└── tests/                     # Native Terraform tests (*.tftest.hcl) with mock_provider
```

## Prerequisites

- Terraform `>= 1.7.0`
- Google Cloud SDK (`gcloud`) authenticated with permissions to create project resources and IAM bindings
- Optional local tooling: `tflint`, `trivy`, `pre-commit`

## Quickstart

### 1. Bootstrap Remote State & GCP APIs (One-Time)

```bash
cd bootstrap
cp terraform.tfvars.example terraform.tfvars
# Edit terraform.tfvars with your project_id and state_bucket_name
terraform init
terraform apply
```

### 2. Deploy an Environment (`dev`, `ai`, `prod`, or `free`)

```bash
cd envs/dev
cp terraform.tfvars.example terraform.tfvars
# Edit terraform.tfvars (set project_id, owner, workstation_users)

terraform init -backend-config="bucket=<your-tfstate-bucket>"
terraform plan
terraform apply
```

### 3. Connect via IAP & Manage Lifecycle

```bash
# Connect via IAP tunnel (no public IP required)
make ssh-dev
# Or directly:
gcloud compute ssh ws-dev --zone=us-central1-a --project=<project_id> --tunnel-through-iap

# Forward a local port (e.g. Jupyter / dev server) over IAP
gcloud compute ssh ws-ai --zone=us-central1-a --project=<project_id> --tunnel-through-iap -- -L 8888:localhost:8888

# Start a workstation after auto-shutdown or nightly stop
make start-dev
```

## FinOps Operations Runbook

- **Temporary Keepalive (prevent idle shutdown during a long build/download)**:
  ```bash
  sudo touch /var/run/workstation-keepalive
  # Remove when done:
  sudo rm -f /var/run/workstation-keepalive
  ```
- **Inspect Idle Watchdog Logs**:
  ```bash
  sudo journalctl -t workstation-idle -n 50
  systemctl status workstation-idle-shutdown.timer
  ```
- **Compute Engine Service Agent for Scheduled Stop/Start**:
  GCE Instance Schedules require the Compute Engine Service Agent (`service-<PROJECT_NUMBER>@compute-system.iam.gserviceaccount.com`) to have permission to stop/start instances. If scheduled stops fail in your project, set `grant_compute_agent_schedule_role = true` in `modules/finops` or grant `roles/compute.instanceAdmin.v1` to the service agent.
- **Persistent Disk Costs**: Stopping a VM halts compute and GPU billing, while persistent disks (`pd-balanced`) continue to accrue storage charges while retained.

## Quality & Testing

```bash
make fmt-check
make validate
make test
make lint
make security
```
