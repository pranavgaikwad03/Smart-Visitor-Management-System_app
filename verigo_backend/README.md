# VeriGo Backend

FastAPI backend for the VeriGo visitor management system.

## Structure

```
verigo_backend/
├── main.py          # FastAPI app, CORS, router mounting
├── database.py      # SQLAlchemy engine, session, get_db
├── models.py        # Society, User, Visitor
├── schemas.py       # Pydantic request/response schemas
├── routers/
│   ├── auth.py      # POST /api/v1/auth/register, /login, forgot-password, reset-password
│   ├── guard.py    # GET/POST/PATCH /api/v1/guard/visitors
│   ├── resident.py # GET /api/v1/resident/visitors
│   └── admin.py     # Societies, users, visitors (admin)
├── requirements.txt
└── venv/            # Create with: python -m venv venv
```

## Setup

```bash
cd verigo_backend
python -m venv venv
# Windows:
venv\Scripts\activate
# macOS/Linux:
source venv/bin/activate
pip install -r requirements.txt
```

If you get `ModuleNotFoundError: No module named 'passlib'` (or any other package), install dependencies from the project folder with the same Python you use to run the app:

```bash
cd verigo_backend
pip install -r requirements.txt
# or, if you use a venv:
venv\Scripts\activate
pip install -r requirements.txt
```

## Run

```bash
uvicorn main:app --reload
```

- API: http://127.0.0.1:8000
- Docs: http://127.0.0.1:8000/docs

## Database (MySQL)

The app uses **MySQL** only. Set `DATABASE_URL` in `verigo_backend/.env`:

```env
DATABASE_URL=mysql+pymysql://root:YOUR_MYSQL_PASSWORD@localhost:3306/verigo
```

Create the database first: `CREATE DATABASE verigo;` in MySQL. Then run `python check_db.py` to test the connection and create tables.

**Full setup:** See **[MYSQL_SETUP.md](MYSQL_SETUP.md)**.

**If societies vanish on refresh:** Keep the **backend** and **MySQL** running when you open or refresh the Super Admin app. If the backend cannot connect to MySQL, the societies list will show an error.

## API prefix

All routes are under `/api/v1`: e.g. `POST /api/v1/auth/login`, `GET /api/v1/guard/visitors?society_id=...`.

## Deployment

- **Docker (API + MySQL):** from repo root run `.\scripts\deploy_docker.ps1` or see **[DEPLOYMENT.md](../DEPLOYMENT.md)**.
- **Env template:** copy `.env.example` to `.env` and set `DATABASE_URL`, `JWT_SECRET_KEY`, `CORS_ORIGINS`.
- **VPS:** use `deploy/nginx/verigo-api.conf` and `deploy/systemd/verigo-api.service`.
