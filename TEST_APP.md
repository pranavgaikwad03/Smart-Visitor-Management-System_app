# How to Test VeriGo

## 1. Test the backend (API only)

### Start the backend

```bash
cd verigo_backend
venv\Scripts\activate
uvicorn main:app --reload
```

- API base: **http://127.0.0.1:8000**
- Interactive docs: **http://127.0.0.1:8000/docs**

### Test with Swagger UI

1. Open **http://127.0.0.1:8000/docs** in your browser.
2. **Register a user**  
   - Find **POST /api/v1/auth/register** → Try it out.  
   - Body example (Guard):
     ```json
     {
       "email": "guard@test.com",
       "password": "<test-password>",
       "full_name": "Test Guard",
       "phone_number": "+1234567890",
       "role": "GUARD"
     }
     ```
   - Execute. You should get 200 and a success message.
3. **Login**  
   - Find **POST /api/v1/auth/login** → Try it out.  
   - Body:
     ```json
     {
       "email": "guard@test.com",
       "password": "<test-password>"
     }
     ```
   - Execute. You should get a **token** and user data in the response.
4. Use the same flow for **POST /api/v1/guard/visitors** (check-in), **GET /api/v1/guard/visitors?society_id=...**, etc. For protected routes you’ll add the token in the **Authorize** box (see below) once we add auth to the backend.

### Test with curl (optional)

```bash
# Register
curl -X POST http://127.0.0.1:8000/api/v1/auth/register -H "Content-Type: application/json" -d "{\"email\":\"guard@test.com\",\"password\":\"<test-password>\",\"full_name\":\"Test Guard\",\"role\":\"GUARD\"}"

# Login
curl -X POST http://127.0.0.1:8000/api/v1/auth/login -H "Content-Type: application/json" -d "{\"email\":\"guard@test.com\",\"password\":\"<test-password>\"}"
```

---

## 2. Test the frontend (Flutter apps)

### Run Guard app (phone or emulator)

```bash
cd verigo_frontend\verigo_guard
flutter pub get
flutter run
```

Pick a device (Chrome, Windows, or an Android/iOS emulator). The app opens on the **login** screen.

- **Without backend wired:** Login always fails (“Login failed. Please try again.”) because the app doesn’t call the API yet.
- **With backend wired:** Set the API base URL in the app (see below) and use the same email/password you used in the backend. Login should succeed and open the dashboard.

### Run other apps

- **Resident:** `cd verigo_frontend\verigo_resident` → `flutter run`
- **Society Admin:** `cd verigo_frontend\verigo_society_admin` → `flutter run`
- **Super Admin:** `cd verigo_frontend\verigo_super_admin` → `flutter run`

---

## 3. Test app + backend together (Guard app)

The **Guard app** is wired to the backend for login and register.

1. **Start the backend** (section 1): `uvicorn main:app --reload`.
2. **Register a user** via Swagger: http://127.0.0.1:8000/docs → **POST /api/v1/auth/register** with role `GUARD` (e.g. email `guard@test.com`, password `<test-password>`).
3. **Set the API base URL** in the Guard app:
   - **Android emulator:** already set to `http://10.0.2.2:8000` in `verigo_frontend/verigo_guard/lib/config/api_config.dart`.
   - **Chrome or Windows:** open `api_config.dart` and use:
     - `const String apiBaseUrl = 'http://127.0.0.1:8000';`
4. Run the Guard app: `cd verigo_frontend\verigo_guard` → `flutter pub get` → `flutter run`.
5. Log in with the same email and password (e.g. `guard@test.com` / `<test-password>`). You should land on the dashboard.

---

## Quick checklist

| Step | Action |
|------|--------|
| 1 | Start backend: `cd verigo_backend` → `uvicorn main:app --reload` |
| 2 | Open http://127.0.0.1:8000/docs and test **POST /auth/register** and **POST /auth/login** |
| 3 | Run Guard app: `cd verigo_frontend\verigo_guard` → `flutter run` |
| 4 | If auth is wired to backend, log in with the same email/password from step 2 |
