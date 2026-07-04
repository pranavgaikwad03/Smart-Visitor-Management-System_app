"""
VeriGo Backend - FastAPI application.
Run: uvicorn main:app --reload
"""
import logging
import os
import secrets
from fastapi import Depends, FastAPI, HTTPException, status
from fastapi.middleware.cors import CORSMiddleware
from fastapi.openapi.docs import get_swagger_ui_html
from fastapi.responses import JSONResponse
from fastapi.security import HTTPBasic, HTTPBasicCredentials

from database import engine, get_db
from models import Base, User, Society, Visitor, DeviceToken, InAppNotification, ApiClient  # noqa: F401 - ensure tables registered
from routers import auth, guard, resident, admin, api_access

logging.basicConfig(level=logging.INFO)
logger = logging.getLogger(__name__)

app = FastAPI(
    title="VeriGo API",
    description="Backend for VeriGo visitor management",
    version="1.0.0",
    docs_url=None,
    redoc_url=None,
    openapi_url=None,
)

docs_security = HTTPBasic()
SWAGGER_USERNAME = os.getenv("SWAGGER_USERNAME", "verigo_admin")
SWAGGER_PASSWORD = os.getenv("SWAGGER_PASSWORD")
if not SWAGGER_PASSWORD:
    raise RuntimeError("SWAGGER_PASSWORD must be set in the environment")


def verify_docs_access(credentials: HTTPBasicCredentials = Depends(docs_security)):
    username_ok = secrets.compare_digest(credentials.username, SWAGGER_USERNAME)
    password_ok = secrets.compare_digest(credentials.password, SWAGGER_PASSWORD)
    if not (username_ok and password_ok):
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="Invalid Swagger credentials",
            headers={"WWW-Authenticate": "Basic"},
        )


@app.on_event("startup")
def startup():
    """Create tables on startup."""
    from sqlalchemy import text
    try:
        with engine.connect() as conn:
            conn.execute(text("SELECT 1"))
        Base.metadata.create_all(bind=engine)
        logger.info("Database tables created/verified")
    except Exception as e:
        err = str(e).lower()
        if "access denied" in err or "password" in err or "mysql" in err:
            logger.error(
                "MySQL connection failed. Fix: in verigo_backend create a .env file with:\n"
                "  DATABASE_URL=mysql+pymysql://root:YOUR_MYSQL_PASSWORD@localhost:3306/verigo\n"
                "Ensure MySQL is running and the database 'verigo' exists (CREATE DATABASE verigo;)."
            )
        else:
            logger.exception("Database error at startup: %s", e)


_cors_raw = os.getenv("CORS_ORIGINS", "*")
_cors_origins = [o.strip() for o in _cors_raw.split(",") if o.strip()] or ["*"]

app.add_middleware(
    CORSMiddleware,
    allow_origins=_cors_origins,
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

# Mount routers under /api/v1
app.include_router(auth.router, prefix="/api/v1")
app.include_router(guard.router, prefix="/api/v1")
app.include_router(resident.router, prefix="/api/v1")
app.include_router(admin.router, prefix="/api/v1")
app.include_router(api_access.router, prefix="/api/v1")


@app.get("/")
def home():
    return {"message": "VeriGo API", "docs": "/docs"}


@app.get("/health")
def health():
    return {"status": "ok"}


@app.get("/docs", include_in_schema=False)
def custom_swagger_ui(_: HTTPBasicCredentials = Depends(verify_docs_access)):
    return get_swagger_ui_html(
        openapi_url="/openapi.json",
        title="VeriGo API Docs",
    )


@app.get("/openapi.json", include_in_schema=False)
def openapi_json(_: HTTPBasicCredentials = Depends(verify_docs_access)):
    return JSONResponse(app.openapi())
