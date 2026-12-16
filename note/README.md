# Lost & Found — Easy DevOps Demonstration Guide

Welcome! This folder contains simple, step-by-step guides to explain **why** each DevOps tool is used in the Lost & Found project and **how to demonstrate** it in easy commands.

## How All Tools Work Together

1. **Terraform** creates and protects the shared Docker network (`lostandfound_mern_network`) and 3 storage volumes (for MongoDB and Nagios) so important data is never deleted by mistake.
2. **Docker Compose** runs the Lost & Found app (`frontend`, `backend`, `mongo`) inside containers connected to that network and storage.
3. **Nagios Core** watches the running app (`frontend`, `backend`, `mongo`, and a test target) and logs alerts if anything goes down.
4. **Ansible** and **Puppet** show two different ways of automating server setup and configuration on separate, safe target containers so they never break the live app.

## Separate Tool Guides

1. [01-docker-compose.md](file:///Users/piyushsengar/Desktop/Development/Mern%20Stack/LostAndFound/note/01-docker-compose.md) — Running the MERN App in Containers
2. [02-terraform.md](file:///Users/piyushsengar/Desktop/Development/Mern%20Stack/LostAndFound/note/02-terraform.md) — Protecting Shared Network & Storage
3. [03-ansible.md](file:///Users/piyushsengar/Desktop/Development/Mern%20Stack/LostAndFound/note/03-ansible.md) — Agentless Server Setup & Automation
4. [04-puppet.md](file:///Users/piyushsengar/Desktop/Development/Mern%20Stack/LostAndFound/note/04-puppet.md) — Declarative Configuration Enforcement
5. [05-nagios.md](file:///Users/piyushsengar/Desktop/Development/Mern%20Stack/LostAndFound/note/05-nagios.md) — Live Health Monitoring & Alerts

## One-Command Full Check

Run this from the main project folder to verify all tools at once:

```bash
bash devops/scripts/final-demo.sh
```

*(If your terminal uses an external `HTTP_PROXY`, run with `NO_PROXY=localhost,127.0.0.1 bash devops/scripts/final-demo.sh`.)*
