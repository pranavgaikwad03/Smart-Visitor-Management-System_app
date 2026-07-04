# VeriGo Deployment Guide

This repo includes Docker, CI workflows, VPS templates, and build scripts for backend + all Flutter apps.

## Quick start (local Docker)

```powershell
cd d:\flutter_projects\first_app
.\scripts\deploy_docker.ps1
```

API: http://localhost:8000 · Docs: http://localhost:8000/docs (Swagger login from `.env`)

Stop stack: `.\scripts\deploy_docker.ps1 -Down`

Linux/macOS: `./scripts/deploy_docker.sh`

---

## Backend

### Option A — Docker Compose (recommended for dev/staging)

1. Copy env: `cp .env.example .env` (repo root)
2. Edit `MYSQL_ROOT_PASSWORD`, `JWT_SECRET_KEY`, `SWAGGER_PASSWORD`
3. Run: `docker compose up -d --build`
4. Check: `curl http://localhost:8000/health`

Files: `docker-compose.yml`, `verigo_backend/Dockerfile`, `verigo_backend/.env.example`

### Option B — VPS (production)

1. Clone repo to `/opt/verigo`
2. Install Python 3.11, MySQL, nginx
3. Copy `verigo_backend/.env.example` → `verigo_backend/.env` and set production values
4. `cd verigo_backend && python3 -m venv venv && ./venv/bin/pip install -r requirements.txt`
5. Install systemd unit: `deploy/systemd/verigo-api.service`
6. Install nginx: `deploy/nginx/verigo-api.conf` (replace `api.yourdomain.com`)
7. `sudo certbot --nginx -d api.yourdomain.com`

**Required env vars**

| Variable | Description |
|----------|-------------|
| `DATABASE_URL` | `mysql+pymysql://user:pass@host:3306/verigo` |
| `JWT_SECRET_KEY` | Long random secret |
| `SWAGGER_USERNAME` / `SWAGGER_PASSWORD` | Protect `/docs` |
| `CORS_ORIGINS` | e.g. `https://admin.yourdomain.com` (not `*` in prod) |

---

## Frontend (Flutter APKs)

Each app must be built with your public API URL (HTTPS in production):

```powershell
# One app
cd verigo_frontend\verigo_guard
.\build_apk_release.bat https://api.yourdomain.com

# Or from repo root (all apps)
$env:VERIGO_API_URL = "https://api.yourdomain.com"
.\scripts\build_all_apks.ps1 -ApiUrl $env:VERIGO_API_URL
```

APKs are copied to each app's `releases/` folder.

| App | Folder |
|-----|--------|
| Guard | `verigo_frontend/verigo_guard` |
| Resident | `verigo_frontend/verigo_resident` |
| Society Admin | `verigo_frontend/verigo_society_admin` |
| Super Admin | `verigo_frontend/verigo_super_admin` |

**Play Store:** use `flutter build appbundle --release --dart-define=API_BASE_URL=https://api.yourdomain.com` and configure release signing in `android/app/build.gradle.kts`.

**Debug builds** allow HTTP to local/dev servers; **release** builds require HTTPS for production APIs.

---

## GitHub Actions

| Workflow | Trigger | Purpose |
|----------|---------|---------|
| `backend-docker.yml` | Push to `main` (backend paths) | Build & smoke-test API Docker image |
| `build-flutter-apks.yml` | Tag `v*` or manual | Build all 4 release APKs; set `api_base_url` input |

Download APK artifacts from the Actions run after a manual workflow dispatch.

---

## Production checklist

- [ ] Strong `JWT_SECRET_KEY` and Swagger password
- [ ] MySQL not exposed publicly (or firewall + strong password)
- [ ] API behind HTTPS (nginx + Let's Encrypt)
- [ ] `CORS_ORIGINS` set to real origins (not `*`)
- [ ] All APKs built with same `API_BASE_URL`
- [ ] Backend + MySQL running before opening admin apps
