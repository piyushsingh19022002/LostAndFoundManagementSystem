# DevOps Integration Audit & Demonstration Summary

## 1. Integrated Architecture

1. **Terraform (`devops/terraform/`):** Owns the shared Docker bridge network (`lostandfound_mern_network`) and persistent volumes (`lostandfound_lostfound_mongo_data`, `nagios_lostfound_nagios_data`, `nagios_lostfound_nagios_logs`) with `prevent_destroy = true`.
2. **MERN Docker Compose (`docker-compose.yml`):** Consumes `lostandfound_mern_network` and `lostandfound_lostfound_mongo_data` as `external: true` and runs `lostfound_frontend_prod` (`5173:80`), `lostfound_backend_prod` (`5002:5002`), and `lostfound_mongo` (`27017/tcp` internal).
3. **Nagios Docker Compose (`devops/nagios/docker-compose.yml`):** Consumes `lostandfound_mern_network`, `nagios_lostfound_nagios_data`, and `nagios_lostfound_nagios_logs` as `external: true`, running `lostfound_nagios` (`8081:80`) and `lostfound_nagios_test_target` (`80/tcp`).
4. **Puppet (`devops/puppet/`) & Ansible (`devops/ansible/`):** Remain isolated in their own lab networks (`puppet_puppet_isolated_net`, `ansible-practical1-network`) so configuration-management labs never destabilize MERN or Nagios.

## 2. Resource Ownership Matrix

| Resource | Owner | Referenced By |
| :--- | :--- | :--- |
| `lostandfound_mern_network` | Terraform (`docker_network.mern`) | Root Compose & Nagios Compose (`external: true`) |
| `lostandfound_lostfound_mongo_data` | Terraform (`docker_volume.mongo_data`) | Root Compose (`external: true`) |
| `nagios_lostfound_nagios_data` | Terraform (`docker_volume.nagios_data`) | Nagios Compose (`external: true`) |
| `nagios_lostfound_nagios_logs` | Terraform (`docker_volume.nagios_logs`) | Nagios Compose (`external: true`) |
| `lostfound_{frontend_prod,backend_prod,mongo}` | Root Docker Compose | Monitored by Nagios |
| `lostfound_nagios`, `lostfound_nagios_test_target` | Nagios Docker Compose | Connected to `lostandfound_mern_network` |
| `ansible-practical1-target` | Ansible Docker Compose | Ansible (`community.docker.docker`) |
| `lostfound-puppet-lab` | Puppet Docker Compose | Ephemeral `puppet apply` runs |
