# Connect FastAPI to MySQL

## 1. Create the database in MySQL

Open **MySQL Command Line**, **MySQL Workbench**, or **phpMyAdmin** and run:

```sql
CREATE DATABASE verigo;
```

(Or in MySQL Workbench: right-click under Schemas → Create Schema → name: `verigo`.)

## 2. Set your MySQL password in `.env`

Edit `verigo_backend/.env` and set `DATABASE_URL` with your MySQL **root** password:

```env
DATABASE_URL=mysql+pymysql://root:YOUR_MYSQL_PASSWORD@localhost:3306/verigo
```

- Replace `YOUR_MYSQL_PASSWORD` with the **exact** password you use to log in as `root` in MySQL Workbench or `mysql -u root -p`.
- If your password is **empty**, use: `mysql+pymysql://root:@localhost:3306/verigo` (colon after `root`, nothing after it).
- If the password contains special characters, URL-encode: `@` → `%40`, `#` → `%23`, `%` → `%25` (e.g. `pass%123` → `pass%25123`).

## 3. Install the MySQL driver and create tables

Open **Command Prompt** or **PowerShell**, then run:

```powershell
cd d:\flutter_projects\first_app\verigo_backend
.\venv\Scripts\activate
pip install pymysql
python check_db.py
```

You should see: `Connected successfully.` and `Done. Tables created.`

If you get **`ModuleNotFoundError: No module named 'pymysql'`**, run `pip install pymysql` inside the same terminal after activating the venv (as above).

If pip fails with **"Could not find a suitable TLS CA certificate bundle"**, run this once before `pip install`:

```powershell
$env:SSL_CERT_FILE = $null
$env:REQUESTS_CA_BUNDLE = $null
pip install pymysql
```

Or use trusted hosts: `pip install --trusted-host pypi.org --trusted-host files.pythonhosted.org pymysql`

## 4. Start the FastAPI backend

```powershell
uvicorn main:app --reload
```

The API will use MySQL.

### Where to see tables in MySQL Workbench

1. In the **left panel**, expand your connection (e.g. "Local instance MySQL80").
2. Under **SCHEMAS**, find **`verigo`** (your database). If you don’t see it, **right‑click "SCHEMAS" → Refresh All**.
3. Expand **`verigo`** → expand **Tables**.
4. You should see **societies**, **users**, **visitors**.

If **Tables** under `verigo` is empty, create the tables by running (in a terminal, with venv activated):

```powershell
cd d:\flutter_projects\first_app\verigo_backend
.\venv\Scripts\activate
python check_db.py
```

You should see `Done. Tables created.` Then in MySQL Workbench, **right‑click "Tables" under verigo → Refresh All**.

## Troubleshooting

| Problem | Fix |
|--------|-----|
| **No module named 'pymysql'** | Activate venv, then run: `pip install pymysql` |
| **TLS CA certificate bundle / invalid path** | Clear cert env: `$env:SSL_CERT_FILE=$null; $env:REQUESTS_CA_BUNDLE=$null` then run `pip install pymysql` again. Or use: `pip install --trusted-host pypi.org --trusted-host files.pythonhosted.org pymysql` |
| **Access denied (1045) for user 'root'@'localhost'** | **1.** Confirm the password: open MySQL Workbench (or run `mysql -u root -p`), log in with the password you put in `.env`. If that login fails, the password is wrong—reset it in MySQL or use the correct one. **2.** If the password contains `%`, encode it in `.env` as `%25` (e.g. `mypass%123` → `mypass%25123`). **3.** Or create a dedicated user: in MySQL run `CREATE USER 'verigo'@'localhost' IDENTIFIED BY 'YourPassword';` then `GRANT ALL ON verigo.* TO 'verigo'@'localhost';` and in `.env` use `mysql+pymysql://verigo:YourPassword@localhost:3306/verigo`. |
| **Unknown database 'verigo'** | Run `CREATE DATABASE verigo;` in MySQL. |
| **Can't connect to MySQL server** | Start the MySQL service (e.g. Windows: Services → MySQL80 → Start). |
| **Don't see tables in MySQL Workbench** | **1.** Run `python check_db.py` from `verigo_backend` (with venv active) to create tables. **2.** In Workbench: SCHEMAS → **verigo** → Tables (expand both). **3.** Right‑click **SCHEMAS** or **Tables** → **Refresh All**. |
