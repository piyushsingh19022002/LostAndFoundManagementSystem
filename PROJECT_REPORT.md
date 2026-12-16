# Project Report — Containerized Infrastructure Automation & Monitoring Platform

## 1. Project Introduction

**Project Title:** Containerized Infrastructure Automation & Monitoring Platform
**Sample Application:** Lost & Found MERN Stack Application

All infrastructure provisioning, configuration management, monitoring, and container orchestration components are integrated and verified locally on Apple Silicon (`arm64` / `aarch64`) using Docker Desktop.

---

## 2. DevOps Architecture & Tool Responsibilities

### A. Terraform (`devops/terraform/`) — Shared Docker Infrastructure
- **Why Used:** Provides declarative Infrastructure as Code (IaC) ownership for shared, stateful Docker infrastructure, preventing accidental deletion via `lifecycle { prevent_destroy = true }`.
- **Managed Resources:** `docker_network.mern` (`lostandfound_mern_network`), `docker_volume.mongo_data` (`lostandfound_lostfound_mongo_data`), `docker_volume.nagios_data` (`nagios_lostfound_nagios_data`), and `docker_volume.nagios_logs` (`nagios_lostfound_nagios_logs`).

### B. Docker Compose (`docker-compose.yml`) — Application Containers
- **Why Used:** Orchestrates the MERN application containers (`lostfound_frontend_prod` on `:5173`, `lostfound_backend_prod` on `:5002`, and `lostfound_mongo` on internal `27017/tcp`), consuming `lostandfound_mern_network` and `lostandfound_lostfound_mongo_data` as `external: true`.

### C. Nagios Core (`devops/nagios/`) — Actual Application Monitoring
- **Why Used:** Monitors live availability of `lostfound-frontend` (`:80`), `lostfound-backend` (`:5002`), `lostfound-mongo` (`:27017`), and `lostfound-test-target` (`:80`) on `lostandfound_mern_network`, exposing an authenticated web UI at `http://localhost:8081/nagios4/` and logging structured alerts via `notify-local.sh`.

### D. Ansible (`devops/ansible/`) — Designated Configuration-Management Target
- **Why Used:** Demonstrates agentless, idempotent configuration management via `playbooks/site.yml`, `playbooks/ping.yml`, and the reusable `lostfound_setup` role.
- **Managed Target & Configuration:** Targets `lostfound-ansible-target` (`community.docker.docker`) on `lostfound-ansible-network`, provisioning the `lostfound` service user/group, `/opt/lostfound/{config,logs,uploads}` directory hierarchy, `/opt/lostfound/config/runtime.conf` from a Jinja2 template, and the `Reload lostfound runtime config` handler.

### E. Puppet (`devops/puppet/`) — Designated Configuration-Enforcement Target
- **Why Used:** Demonstrates declarative state enforcement and ERB templating via `manifests/site.pp` and the reusable `lostfound` module (`lostfound` + `lostfound::config`).
- **Managed Target & Configuration:** Runs ephemerally (`--rm`) on ARM64 in `lostfound-puppet-lab:latest` (`puppet_isolated_net`), enforcing the `lostfound-svc` user/group, `/etc/lostfound/service-policy.conf`, `/opt/lostfound-puppet/{config,logs}`, and `/opt/lostfound-puppet/config/service-baseline.conf` without `systemd`.

### F. Why Ansible and Puppet Use Separate Targets
Production MERN and Nagios containers are immutable Compose-managed services. Running both Ansible and Puppet against the same live container would introduce conflicting state ownership and configuration drift. Separating `lostfound-ansible-target` and `puppet-lab` preserves production stability and clean tool boundaries.

---

## 3. Integrated Verification (`devops/scripts/final-demo.sh`)

| Section | Checks | Summary Evidence |
| :--- | :--- | :--- |
| **A. Docker / MERN** | 8 | `lostfound_frontend_prod`, `lostfound_backend_prod`, `lostfound_mongo` `(healthy)`; `:5173/`, `:5002/`, `/api/lost-items` `200 OK`; MongoDB `ping ok=1` |
| **B. Nagios Core** | 4 | `lostfound_nagios` `(healthy)`; `:8081/nagios4/` (`401`->`200`); `nagios4 -v` `Total Errors: 0`; all 5 `lostfound-*` services `OK` in `status.dat` |
| **C. Terraform** | 4 | `fmt -check`, `validate`, `state list` (all 4 shared resources), `plan -detailed-exitcode` (`0` drift) |
| **D. Ansible** | 3 | Inventory parsed (`lostfound-ansible-target`); `playbooks/site.yml --syntax-check`; `playbooks/ping.yml` (`ok=3 changed=0 failed=0`) |
| **E. Puppet** | 2 | Puppet `8.4.0`; `manifests/site.pp` and `modules/lostfound/manifests/{init,config}.pp` passed `puppet parser validate` |

---

## 4. Verified vs. Untested Summary

- **Verified:** MERN Dockerization + Nginx + MongoDB persistence; Terraform shared infrastructure ownership; Nagios service monitoring + auth + alert logging; Ansible `site.yml` (2-run idempotency) & `ping.yml`; Puppet `site.pp` + `lostfound` module (2-run idempotency); Final Integrated Demo (`21/21` checks passed).
- **Not Tested:** Cloudinary image upload (`POST /api/upload`) and multi-client Socket.IO chat room messaging.
