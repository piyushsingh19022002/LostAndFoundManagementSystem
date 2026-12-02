# Practicals — Complete DevOps Lab Summary

## Completed Components
- **Docker / MERN Stack:** `docker-compose.yml` (`lostfound_frontend_prod` Nginx `:5173`, `lostfound_backend_prod` Express `:5002`, `lostfound_mongo` MongoDB 7) consuming Terraform-managed external network & volume.
- **Terraform Integration with Docker Infrastructure (`devops/terraform/`):** Manages `lostandfound_mern_network`, `lostandfound_lostfound_mongo_data`, `nagios_lostfound_nagios_data`, and `nagios_lostfound_nagios_logs` (`prevent_destroy = true`, `terraform import`, `0` drift).
- **Puppet (`devops/puppet/`):** Isolated ARM64 Puppet `8.4.0` Apply lab (Practicals 1–5, `lostfound` module).
- **Nagios Core (`devops/nagios/`):** ARM64 Nagios 4 Core (`:8081/nagios4/`, Practicals 1–4, `OK -> CRITICAL -> OK`, `scope=service` alerts, CGI reports).
- **Ansible (`devops/ansible/`):** `ansible [core 2.22.0]` (Practicals 1–5, `lostfound_setup` role).

---

## Final Integrated Demonstration (`bash devops/scripts/final-demo.sh`)

```bash
bash devops/scripts/final-demo.sh
```
- **Result:** `SUMMARY: PASS=20  FAIL=0` (exit `0`) across Docker/MERN (`8/8`), Nagios (`4/4`), Integrated Terraform (`4/4`), Ansible (`2/2`), and Puppet (`2/2`).
