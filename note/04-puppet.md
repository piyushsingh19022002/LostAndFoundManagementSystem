# 4. Puppet Guide

## Why We Use Puppet
- **Problem without it:** Even after a server is set up, config files or permissions can drift over time.
- **What it solves:** Puppet is a **declarative** configuration tool—you describe the exact end state you want (users, folders, file permissions, templates), and Puppet enforces it automatically.

## Why It Uses Its Own Target (`puppet-lab`)
Puppet runs inside an ephemeral ARM64 Ubuntu container (`lostfound-puppet-lab:latest`) using `--rm`. Using a separate target prevents Puppet and Ansible from fighting over the same container, and keeps production MERN containers untouched.

---

## Step-by-Step Demo

Run these commands from the **main project folder**:

### Step 1: Check Puppet version
```bash
docker compose -f devops/puppet/docker-compose.yml run --rm puppet-lab puppet --version
```
You should see `8.4.0`.

### Step 2: Validate Puppet manifest syntax
```bash
docker compose -f devops/puppet/docker-compose.yml run --rm puppet-lab bash -c "
  puppet parser validate /puppet/manifests/site.pp &&
  puppet parser validate /puppet/modules/lostfound/manifests/init.pp &&
  puppet parser validate /puppet/modules/lostfound/manifests/config.pp
"
```
No output and exit code `0` means syntax is valid.

### Step 3: Run the full Puppet apply & idempotency script
```bash
docker compose -f devops/puppet/docker-compose.yml run --rm puppet-lab bash /puppet/scripts/run-puppet-apply.sh
```
This script automatically runs:
1. Syntax validation
2. Dry run (`--noop`)
3. First apply (creates `lostfound-svc` user/group, `/opt/lostfound-puppet/config/service-baseline.conf`, and `/etc/lostfound/service-policy.conf` → exit code `2`)
4. Second apply (confirms **idempotency** → exit code `0`, zero extra changes)
5. Prints the generated config files so you can show the result.
