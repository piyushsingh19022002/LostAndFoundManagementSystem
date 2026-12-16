# DevOps Integration Audit & Resource Ownership

## 1. Integrated Architecture

1. **Terraform (`devops/terraform/`):** Owns shared Docker infrastructure (`lostandfound_mern_network`, `lostandfound_lostfound_mongo_data`, `nagios_lostfound_nagios_data`, `nagios_lostfound_nagios_logs`) with `prevent_destroy = true`.
2. **Docker Compose (`docker-compose.yml`):** Owns the MERN application containers (`lostfound_frontend_prod`, `lostfound_backend_prod`, `lostfound_mongo`), consuming `lostandfound_mern_network` and `lostandfound_lostfound_mongo_data` as `external: true`.
3. **Nagios Core (`devops/nagios/docker-compose.yml`):** Owns live application monitoring (`lostfound_nagios`, `lostfound_nagios_test_target`), consuming `lostandfound_mern_network`, `nagios_lostfound_nagios_data`, and `nagios_lostfound_nagios_logs` as `external: true`.
4. **Ansible (`devops/ansible/`):** Manages its designated configuration-management target (`lostfound-ansible-target` on `lostfound-ansible-network`) via `playbooks/site.yml` and role `lostfound_setup`.
5. **Puppet (`devops/puppet/`):** Enforces declarative policy on its designated ephemeral configuration-enforcement target (`puppet-lab` / `lostfound-puppet-lab:latest` on `puppet_isolated_net`) via `manifests/site.pp` and the `lostfound` module.

## 2. Why Ansible and Puppet Use Separate Targets
- **No dual-master conflicts:** Having both Ansible and Puppet manage the same host or container would cause competing edits and configuration drift.
- **Immutable production containers:** The MERN and Nagios containers are declaratively built and orchestrated by Docker Compose; mutating them in-place via CM tools would break container immutability.

## 3. Resource Ownership Matrix

| Resource | Owner | Referenced By |
| :--- | :--- | :--- |
| `lostandfound_mern_network` | Terraform (`docker_network.mern`) | Root Compose & Nagios Compose (`external: true`) |
| `lostandfound_lostfound_mongo_data` | Terraform (`docker_volume.mongo_data`) | Root Compose (`external: true`) |
| `nagios_lostfound_nagios_data` | Terraform (`docker_volume.nagios_data`) | Nagios Compose (`external: true`) |
| `nagios_lostfound_nagios_logs` | Terraform (`docker_volume.nagios_logs`) | Nagios Compose (`external: true`) |
| `lostfound_{frontend_prod,backend_prod,mongo}` | Root Docker Compose | Monitored by Nagios |
| `lostfound_nagios`, `lostfound_nagios_test_target` | Nagios Docker Compose | Connected to `lostandfound_mern_network` |
| `lostfound-ansible-target` | Ansible Docker Compose | Ansible (`community.docker.docker`) |
| `lostfound-puppet-lab` | Puppet Docker Compose | Ephemeral `puppet apply` runs |
