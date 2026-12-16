# Changelog

## DevOps Consolidation & Refactoring

### Added
- `devops/ansible/playbooks/site.yml`: Unified Ansible site playbook configuring `lostfound-ansible-target` with baseline runtime packages, `lostfound` service user/group, `/opt/lostfound/{config,logs,uploads}`, `runtime.conf` template, and reload handler.

### Changed
- `devops/ansible/docker-compose.yml`, `devops/ansible/inventory/hosts.ini`: Renamed isolated Ansible target and network to `lostfound-ansible-target` and `lostfound-ansible-network`.
- `devops/ansible/playbooks/ping.yml`, `devops/ansible/roles/lostfound_setup/*`: Replaced generic lab variables and paths with Lost & Found runtime configuration.
- `devops/puppet/manifests/site.pp`, `devops/puppet/files/lostfound-lab.conf`, `devops/puppet/modules/lostfound/*`, `devops/puppet/scripts/run-puppet-apply.sh`: Enforced Lost & Found service baseline (`/etc/lostfound/service-policy.conf`, `/opt/lostfound-puppet/config/service-baseline.conf`) via `site.pp` and the `lostfound` module (`--modulepath=/puppet/modules`).
- `devops/nagios/conf/lostfound.cfg`: Cleaned practical-specific comments while keeping all host, service, and notification definitions intact.
- `devops/scripts/final-demo.sh`: Updated Ansible and Puppet verification checks for `lostfound-ansible-target`, `playbooks/site.yml`, `manifests/site.pp`, and `lostfound` module.
- `README.md`, `PROJECT_REPORT.md`, `devops/INTEGRATION_AUDIT.md`, `devops/FINAL_DEMO.md`: Documented tool responsibilities and why Ansible and Puppet use separate isolated targets.

### Removed
- `devops/ansible/playbooks/practical{2,3,4,5}.yml` and `devops/ansible/templates/app.conf.j2`
- `devops/puppet/manifests/practical{2,3,4,4_subscribe,5}.pp` and `devops/puppet/scripts/run-practical{2,3,4,5}.sh`
- `PRACTICALS.md`

## Terraform Infrastructure Integration & Cleanup

### Added
- `devops/terraform/{versions.tf,provider.tf,variables.tf,main.tf,outputs.tf,terraform.tfvars.example,.gitignore,README.md}`: Integrated Terraform root configuration managing `lostandfound_mern_network`, `lostandfound_lostfound_mongo_data`, `nagios_lostfound_nagios_data`, and `nagios_lostfound_nagios_logs` with `prevent_destroy = true`.

### Changed
- `docker-compose.yml`: Declared `lostfound_mongo_data` and `mern_network` as `external: true` referencing Terraform-managed resources.
- `devops/nagios/docker-compose.yml`: Declared `lostfound_nagios_data` and `lostfound_nagios_logs` as `external: true` referencing Terraform-managed volumes.
