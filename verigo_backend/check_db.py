"""
Test MySQL connection and create tables.
Run from verigo_backend: python check_db.py
"""
from dotenv import load_dotenv
load_dotenv()

from database import engine, Base
from models import Society, User, Visitor  # noqa: F401 - need models for create_all

def main():
    import os
    url = os.getenv("DATABASE_URL", "")
    if not url or "mysql" not in url:
        print("Set DATABASE_URL in .env to MySQL, e.g.:")
        print("  DATABASE_URL=mysql+pymysql://root:YOUR_PASSWORD@localhost:3306/verigo")
        return
    print("Connecting to MySQL...")
    try:
        with engine.connect() as conn:
            print("Connected successfully.")
        print("Creating tables (societies, users, visitors)...")
        Base.metadata.create_all(bind=engine)
        print("Done. Tables created.")
        print("In MySQL Workbench: Schemas -> verigo -> Tables")
    except Exception as e:
        print(f"Error: {e}")
        print("\nCheck:")
        print("  1. MySQL server is running (e.g. MySQL80 service on Windows).")
        print("  2. Database 'verigo' exists: in MySQL run  CREATE DATABASE verigo;")
        print("  3. .env: DATABASE_URL=mysql+pymysql://root:YOUR_PASSWORD@localhost:3306/verigo")
        print("     If password has @ or #, use %40 or %23 (e.g. pass@word -> pass%40word)")
        raise

if __name__ == "__main__":
    main()
