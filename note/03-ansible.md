# 3. Ansible Guide

## Why We Use Ansible
- **Problem without it:** Setting up a server manually (creating users, folders, config files) is slow and error-prone.
- **What it solves:** Ansible automates server setup **without needing an agent** installed on the target. You write YAML playbooks, and Ansible makes sure the server matches that setup every time (**idempotency**).

## Why It Uses Its Own Target (`lostfound-ansible-target`)
Our live MERN containers are already built by Docker Compose. Instead of modifying live app containers, Ansible manages a dedicated Ubuntu container (`lostfound-ansible-target`) so both can be demonstrated safely.

---

## Step-by-Step Demo

### Step 1: Go to the Ansible folder
```bash
cd devops/ansible
```

### Step 2: Check the inventory (target list)
```bash
ansible-inventory --list
```
You will see `lostfound-ansible-target` under the `targets` group.

### Step 3: Test connection (Ping)
```bash
ansible-playbook playbooks/ping.yml
```
You should see `ok=3 changed=0 failed=0` and a message showing the `ansible` user and `aarch64` architecture.

### Step 4: Run the full Lost & Found setup playbook
```bash
ansible-playbook playbooks/site.yml
```
This installs baseline tools, creates the `lostfound` user/group, creates `/opt/lostfound/{config,logs,uploads}`, generates `/opt/lostfound/config/runtime.conf` from a Jinja2 template, and runs the reload handler if the config changed.

### Step 5: Prove Idempotency (run it a second time)
```bash
ansible-playbook playbooks/site.yml
```
On the second run, you will see **`changed=0`**, proving Ansible does not redo work that is already in the right state.

### Step 6: Inspect the generated config on the target
```bash
docker exec lostfound-ansible-target cat /opt/lostfound/config/runtime.conf
```
