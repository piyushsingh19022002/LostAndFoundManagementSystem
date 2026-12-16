# 5. Nagios Core Monitoring Guide

## Why We Use Nagios
- **Problem without it:** If the backend, frontend, or database crashes silently, users find out before the developer does.
- **What it solves:** Nagios continuously checks whether all Lost & Found services are alive and responding, shows their status in a web dashboard, and logs alerts when a service goes down or recovers.

## What Nagios Monitors
1. **`lostfound-frontend`** — HTTP on port `80`
2. **`lostfound-backend`** — HTTP on port `5002` + TCP port `5002`
3. **`lostfound-mongo`** — TCP port `27017`
4. **`lostfound-test-target`** — Dedicated HTTP test container for safely testing failure alerts

---

## Step-by-Step Demo

### Step 1: Validate Nagios configuration
```bash
docker exec lostfound_nagios nagios4 -v /etc/nagios4/nagios.cfg
```
Look for `Total Errors:   0`.

### Step 2: Open the Nagios Web Dashboard
1. Open **`http://localhost:8081/nagios4/`** in your browser.
2. Log in with:
   - **Username:** `nagiosadmin`
   - **Password:** stored in your local `devops/nagios/.env` file (`NAGIOS_PASS`). To view it safely in your terminal:
     ```bash
     grep '^NAGIOS_PASS=' devops/nagios/.env
     ```
3. Click **Services** in the left sidebar to show all 5 `lostfound-*` checks are **OK** (green).

### Step 3: Check current service status from terminal
```bash
NO_PROXY=localhost,127.0.0.1 bash devops/scripts/final-demo.sh
```
Section **B. Nagios Core Monitoring** prints the live status of all 5 monitored services.

### Step 4: (Optional) Demonstrate Failure & Recovery Alert Logging
This safely stops only the dummy `nagios-test-target` container (not MERN), waits for Nagios to log `CRITICAL`, then restarts it and waits for `OK`:
```bash
bash devops/nagios/scripts/test-failure-recovery.sh
```
To view the alert log afterwards:
```bash
docker exec lostfound_nagios tail -n 10 /var/lib/nagios4/notifications/alerts.log
```
