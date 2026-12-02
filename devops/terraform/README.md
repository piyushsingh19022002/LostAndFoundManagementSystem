# Terraform Integration with Docker Infrastructure (`devops/terraform/`)

## Overview

Terraform provides declarative Infrastructure as Code (IaC) ownership for the **four shared Docker infrastructure resources** used by the Lost & Found MERN stack and Nagios Core monitoring:

1. **Shared Docker Bridge Network:** `lostandfound_mern_network` (`docker_network.mern`)
2. **MongoDB Persistent Volume:** `lostandfound_lostfound_mongo_data` (`docker_volume.mongo_data`)
3. **Nagios Data Volume:** `nagios_lostfound_nagios_data` (`docker_volume.nagios_data`)
4. **Nagios Logs Volume:** `nagios_lostfound_nagios_logs` (`docker_volume.nagios_logs`)

## Ownership Boundaries & State Protection

- **Terraform owns** only the shared Docker network and the three persistent volumes listed above.
- **Docker Compose owns** the application and monitoring containers (`docker-compose.yml` for MERN; `devops/nagios/docker-compose.yml` for Nagios), referencing the Terraform-managed network and volumes as `external: true`.
- **Import & Protection:** All four existing resources were imported into `devops/terraform/terraform.tfstate` via `terraform import` without recreating containers or losing data. Every resource includes `lifecycle { prevent_destroy = true }` to guard against accidental deletion.
- **Git Hygiene:** Terraform state files (`*.tfstate`, `*.tfstate.*`) and provider binaries (`.terraform/`) are excluded by `devops/terraform/.gitignore` and **must never be committed to Git**.

## Safe Verification Commands

```bash
# Check formatting
terraform -chdir=devops/terraform fmt -check

# Validate syntax and configuration
terraform -chdir=devops/terraform validate

# List and inspect tracked state resources
terraform -chdir=devops/terraform state list
terraform -chdir=devops/terraform state show docker_network.mern
terraform -chdir=devops/terraform output

# Read-only drift check (exit 0 = no changes)
terraform -chdir=devops/terraform plan -detailed-exitcode
```
