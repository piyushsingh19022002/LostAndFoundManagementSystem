# 2. Terraform Guide

## Why We Use Terraform
- **Problem without it:** If someone accidentally deletes a Docker network or database volume, all MongoDB data and Nagios logs could be lost.
- **What it solves:** Terraform treats infrastructure as code (**IaC**). It owns the shared Docker network and storage volumes, and locks them with `prevent_destroy = true` so they cannot be accidentally deleted.

## What Terraform Manages in This Project
Located in `devops/terraform/`:
1. `docker_network.mern` (`lostandfound_mern_network`) — Shared network connecting MERN and Nagios.
2. `docker_volume.mongo_data` (`lostandfound_lostfound_mongo_data`) — Persistent MongoDB data.
3. `docker_volume.nagios_data` (`nagios_lostfound_nagios_data`) — Nagios state & alert history.
4. `docker_volume.nagios_logs` (`nagios_lostfound_nagios_logs`) — Nagios logs.

---

## Step-by-Step Demo (Safe & Read-Only)

### Step 1: Check formatting and configuration syntax
```bash
terraform -chdir=devops/terraform fmt -check
terraform -chdir=devops/terraform validate
```
You should see `Success! The configuration is valid.`

### Step 2: List the 4 resources Terraform manages
```bash
terraform -chdir=devops/terraform state list
```
You should see:
- `docker_network.mern`
- `docker_volume.mongo_data`
- `docker_volume.nagios_data`
- `docker_volume.nagios_logs`

### Step 3: Check for drift (make sure real Docker matches code)
```bash
terraform -chdir=devops/terraform plan
```
You should see: `No changes. Your infrastructure matches the configuration.`

*(Note: Never run `terraform destroy` here—`prevent_destroy = true` blocks it to keep your database safe.)*
