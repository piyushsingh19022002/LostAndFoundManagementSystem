# 1. Docker & Docker Compose Guide

## Why We Use Docker & Docker Compose
- **Problem without it:** Everyone's laptop has different Node.js, MongoDB, and Nginx versions, so the app might work on one machine and fail on another.
- **What it solves:** Docker packages each part of the Lost & Found app (Frontend, Backend, Database) into its own clean container. Docker Compose starts and connects all three together with one file (`docker-compose.yml`).

## What Runs in This Project
- **`lostfound_frontend_prod`** — React app served by Nginx on port **`5173`**.
- **`lostfound_backend_prod`** — Express API server on port **`5002`**.
- **`lostfound_mongo`** — MongoDB 7 database on internal port **`27017`**.

---

## Step-by-Step Demo

### Step 1: Check that all containers are running and healthy
```bash
docker ps --filter "name=lostfound" --format "table {{.Names}}\t{{.Status}}\t{{.Ports}}"
```
Look for `(healthy)` next to `lostfound_frontend_prod`, `lostfound_backend_prod`, and `lostfound_mongo`.

### Step 2: Check the Frontend in your browser or terminal
Open `http://localhost:5173/` in your browser, or test in terminal:
```bash
curl -I http://localhost:5173/
```
You should see `HTTP/1.1 200 OK`.

### Step 3: Check the Backend API health
```bash
curl http://localhost:5002/
```
You should see: `{"message":"API is running"}`.

### Step 4: Check the Database connection (via Nginx proxy & MongoDB)
```bash
curl -I http://localhost:5173/api/lost-items
```
And ping MongoDB directly:
```bash
docker exec lostfound_mongo mongosh lostandfound --quiet --eval "db.adminCommand('ping').ok"
```
You should see `1`.
