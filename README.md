# Lost & Found — Containerized MERN & DevOps Lab

## Project Architecture

- **Terraform (`devops/terraform/`):** Owns shared Docker infrastructure (`lostandfound_mern_network`, `lostandfound_lostfound_mongo_data`, `nagios_lostfound_nagios_data`, `nagios_lostfound_nagios_logs`) with `prevent_destroy = true`.
- **MERN Stack (`docker-compose.yml`):** `lostfound_frontend_prod` (Nginx `:5173`), `lostfound_backend_prod` (Express `:5002`), and `lostfound_mongo` (MongoDB 7) consuming Terraform-managed network & volume (`external: true`).
- **Nagios Core (`devops/nagios/`):** `lostfound_nagios` (`:8081/nagios4/`) monitoring `frontend`, `backend`, `mongo`, and `nagios-test-target` using Terraform-managed external network & volumes.
- **Puppet (`devops/puppet/`) & Ansible (`devops/ansible/`):** Isolated ARM64 configuration-management and automation labs (Practicals 1–5 each).

## Final Integrated Demonstration

```bash
bash devops/scripts/final-demo.sh
```

## Documentation

- [devops/terraform/README.md](file:///Users/piyushsengar/Desktop/Development/Mern%20Stack/LostAndFound/devops/terraform/README.md) — Integrated Terraform workflow & ownership boundaries
- [devops/FINAL_DEMO.md](file:///Users/piyushsengar/Desktop/Development/Mern%20Stack/LostAndFound/devops/FINAL_DEMO.md) — Final demonstration guide & verified vs. untested matrix
- [devops/INTEGRATION_AUDIT.md](file:///Users/piyushsengar/Desktop/Development/Mern%20Stack/LostAndFound/devops/INTEGRATION_AUDIT.md) — Integration architecture & resource ownership matrix
- [PROJECT_REPORT.md](file:///Users/piyushsengar/Desktop/Development/Mern%20Stack/LostAndFound/PROJECT_REPORT.md)
- [PRACTICALS.md](file:///Users/piyushsengar/Desktop/Development/Mern%20Stack/LostAndFound/PRACTICALS.md)
- [CHANGELOG.md](file:///Users/piyushsengar/Desktop/Development/Mern%20Stack/LostAndFound/CHANGELOG.md)
