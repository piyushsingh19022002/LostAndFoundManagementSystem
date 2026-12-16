# Lost & Found — Containerized MERN & DevOps Platform

## Architecture & Tool Responsibilities

| Component | Path | Responsibility & Target |
| :--- | :--- | :--- |
| **Terraform** | [devops/terraform/](file:///Users/piyushsengar/Desktop/Development/Mern%20Stack/LostAndFound/devops/terraform) | Shared Docker infrastructure (`lostandfound_mern_network`, `lostandfound_lostfound_mongo_data`, `nagios_lostfound_nagios_data`, `nagios_lostfound_nagios_logs`) with `prevent_destroy = true`. |
| **Docker Compose** | [docker-compose.yml](file:///Users/piyushsengar/Desktop/Development/Mern%20Stack/LostAndFound/docker-compose.yml) | Application containers (`lostfound_frontend_prod` `:5173`, `lostfound_backend_prod` `:5002`, `lostfound_mongo` `:27017` internal) consuming Terraform-managed network & volume. |
| **Nagios Core** | [devops/nagios/](file:///Users/piyushsengar/Desktop/Development/Mern%20Stack/LostAndFound/devops/nagios) | Live application monitoring (`lostfound_nagios` `:8081/nagios4/`) for `frontend`, `backend`, `mongo`, and `nagios-test-target` with Basic Auth and local alert logging. |
| **Ansible** | [devops/ansible/](file:///Users/piyushsengar/Desktop/Development/Mern%20Stack/LostAndFound/devops/ansible) | Designated configuration-management target (`lostfound-ansible-target`) provisioning `/opt/lostfound` runtime directories, `runtime.conf` (Jinja2), and reload handler via `lostfound_setup`. |
| **Puppet** | [devops/puppet/](file:///Users/piyushsengar/Desktop/Development/Mern%20Stack/LostAndFound/devops/puppet) | Designated configuration-enforcement target (`puppet-lab` / `lostfound_puppet_lab` ephemeral ARM64 container) enforcing `/opt/lostfound-puppet` & `/etc/lostfound/service-policy.conf` via `lostfound` module. |

### Why Ansible and Puppet Use Separate Targets
Production MERN containers are built as immutable Docker Compose images (`docker-compose.yml`). Running two configuration-management tools (Ansible and Puppet) against the same live containers would create conflicting state ownership and configuration drift. Keeping `lostfound-ansible-target` and `puppet-lab` on separate isolated targets demonstrates both tools cleanly without mutating production services or MongoDB data.

## Quick Validation & Demonstration

```bash
# Run full read-only integrated verification
bash devops/scripts/final-demo.sh

# Individual tool checks
terraform -chdir=devops/terraform validate
(cd devops/ansible && ansible-playbook --syntax-check playbooks/site.yml && ansible-playbook playbooks/site.yml)
docker compose -f devops/puppet/docker-compose.yml run --rm puppet-lab bash /puppet/scripts/run-puppet-apply.sh
docker exec lostfound_nagios nagios4 -v /etc/nagios4/nagios.cfg
```

## Documentation

- [devops/terraform/README.md](file:///Users/piyushsengar/Desktop/Development/Mern%20Stack/LostAndFound/devops/terraform/README.md) — Terraform IaC ownership boundaries & safe commands
- [devops/INTEGRATION_AUDIT.md](file:///Users/piyushsengar/Desktop/Development/Mern%20Stack/LostAndFound/devops/INTEGRATION_AUDIT.md) — Resource ownership matrix & CM separation rationale
- [devops/FINAL_DEMO.md](file:///Users/piyushsengar/Desktop/Development/Mern%20Stack/LostAndFound/devops/FINAL_DEMO.md) — End-to-end verification guide & limitations
- [PROJECT_REPORT.md](file:///Users/piyushsengar/Desktop/Development/Mern%20Stack/LostAndFound/PROJECT_REPORT.md) — Project-level DevOps architecture and validation report
- [CHANGELOG.md](file:///Users/piyushsengar/Desktop/Development/Mern%20Stack/LostAndFound/CHANGELOG.md) — History of DevOps integration & refactoring
