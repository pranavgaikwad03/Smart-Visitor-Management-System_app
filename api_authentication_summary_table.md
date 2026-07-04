# VERIGO - AUTHENTICATION API QUICK REFERENCE TABLE

## API ENDPOINTS SUMMARY

| **#** | **Endpoint** | **Method** | **Auth Required** | **Purpose** |
|-------|-------------|------------|-------------------|-------------|
| 1 | `/api/v1/auth/register` | POST | No | User registration |
| 2 | `/api/v1/auth/login` | POST | No | User login |
| 3 | `/api/v1/auth/forgot-password` | POST | No | Request password reset |
| 4 | `/api/v1/auth/reset-password` | POST | No | Reset password with token |
| 5 | `/api/v1/auth/verify-reset-token` | POST | No | Verify reset token validity |
| 6 | `/api/v1/auth/refresh-token` | POST | No | Refresh access token |
| 7 | `/api/v1/auth/logout` | POST | Yes | User logout |

---

## 1. REGISTRATION API

| **Property** | **Value** |
|--------------|-----------|
| **URL** | `/api/v1/auth/register` |
| **Method** | `POST` |
| **Request Body** | `{ "email": "string", "password": "string", "fullName": "string", "phoneNumber": "string?", "role": "GUARD\|RESIDENT\|ADMIN" }` |
| **Success (201)** | `{ "success": true, "data": { "userId": "uuid", "email": "string", "fullName": "string", "role": "string", "createdAt": "ISO8601" } }` |
| **Error (400/409)** | `{ "success": false, "message": "string", "errors": [{ "field": "string", "message": "string" }] }` |

---

## 2. LOGIN API

| **Property** | **Value** |
|--------------|-----------|
| **URL** | `/api/v1/auth/login` |
| **Method** | `POST` |
| **Request Body** | `{ "email": "string", "password": "string", "rememberMe": "boolean?" }` |
| **Success (200)** | `{ "success": true, "data": { "token": "JWT", "refreshToken": "string", "expiresIn": 3600, "user": { "userId": "uuid", "email": "string", "fullName": "string", "role": "string" } } }` |
| **Error (401/403)** | `{ "success": false, "message": "string", "errorCode": "INVALID_CREDENTIALS\|ACCOUNT_LOCKED" }` |

---

## 3. FORGOT PASSWORD API

| **Property** | **Value** |
|--------------|-----------|
| **URL** | `/api/v1/auth/forgot-password` |
| **Method** | `POST` |
| **Request Body** | `{ "email": "string" }` |
| **Success (200)** | `{ "success": true, "message": "If the email exists, a password reset link has been sent", "data": { "email": "string", "resetTokenExpiry": "ISO8601" } }` |
| **Error (400/429)** | `{ "success": false, "message": "string", "errorCode": "VALIDATION_ERROR\|RATE_LIMIT" }` |

---

## 4. RESET PASSWORD API

| **Property** | **Value** |
|--------------|-----------|
| **URL** | `/api/v1/auth/reset-password` |
| **Method** | `POST` |
| **Request Body** | `{ "token": "string", "newPassword": "string", "confirmPassword": "string" }` |
| **Success (200)** | `{ "success": true, "message": "Password reset successful", "data": { "userId": "uuid", "passwordResetAt": "ISO8601" } }` |
| **Error (400/401)** | `{ "success": false, "message": "Invalid or expired reset token", "errorCode": "INVALID_RESET_TOKEN" }` |

---

## 5. VERIFY RESET TOKEN API

| **Property** | **Value** |
|--------------|-----------|
| **URL** | `/api/v1/auth/verify-reset-token` |
| **Method** | `POST` |
| **Request Body** | `{ "token": "string" }` |
| **Success (200)** | `{ "success": true, "data": { "email": "string", "expiresAt": "ISO8601" } }` |
| **Error (401)** | `{ "success": false, "message": "Token invalid or expired" }` |

---

## 6. REFRESH TOKEN API

| **Property** | **Value** |
|--------------|-----------|
| **URL** | `/api/v1/auth/refresh-token` |
| **Method** | `POST` |
| **Request Body** | `{ "refreshToken": "string" }` |
| **Success (200)** | `{ "success": true, "data": { "token": "JWT", "refreshToken": "string", "expiresIn": 3600 } }` |
| **Error (401)** | `{ "success": false, "message": "Invalid refresh token" }` |

---

## 7. LOGOUT API

| **Property** | **Value** |
|--------------|-----------|
| **URL** | `/api/v1/auth/logout` |
| **Method** | `POST` |
| **Headers** | `Authorization: Bearer <token>` |
| **Request Body** | `{ "refreshToken": "string?" }` |
| **Success (200)** | `{ "success": true, "message": "Logged out successfully" }` |
| **Error (401)** | `{ "success": false, "message": "Invalid token" }` |

---

## REQUEST/RESPONSE FIELD VALIDATION

| **Field** | **Type** | **Required** | **Validation** |
|-----------|----------|--------------|-----------------|
| `email` | string | Yes | Valid email format, unique |
| `password` | string | Yes | Min 8 chars, 1 uppercase, 1 lowercase, 1 number, 1 special char |
| `fullName` | string | Yes | Min 2 chars, max 100 chars |
| `phoneNumber` | string | No | Valid phone format (E.164) |
| `role` | string | Yes | Enum: `GUARD`, `RESIDENT`, `ADMIN` |
| `token` | string | Yes | Valid JWT/reset token |
| `refreshToken` | string | Yes | Valid refresh token |
| `newPassword` | string | Yes | Same as password validation |
| `confirmPassword` | string | Yes | Must match `newPassword` |
| `rememberMe` | boolean | No | Default: `false` |

---

## HTTP STATUS CODES

| **Code** | **Meaning** | **Used In** |
|----------|-------------|-------------|
| `200 OK` | Success | Login, Forgot Password, Reset Password, Verify Token, Refresh Token, Logout |
| `201 Created` | Resource created | Registration |
| `400 Bad Request` | Validation error | All endpoints |
| `401 Unauthorized` | Invalid credentials/token | Login, Reset Password, Verify Token, Refresh Token, Logout |
| `403 Forbidden` | Account locked/disabled | Login |
| `409 Conflict` | Resource conflict | Registration (email exists) |
| `429 Too Many Requests` | Rate limit exceeded | Login, Forgot Password |
| `500 Internal Server Error` | Server error | All endpoints |

---

## SECURITY FEATURES TABLE

| **Feature** | **Implementation** |
|-------------|-------------------|
| **Password Hashing** | bcrypt, salt rounds ≥ 10 |
| **JWT Algorithm** | HS256 or RS256 |
| **Token Expiry** | Access: 1 hour, Refresh: 7 days |
| **HTTPS** | Required for all endpoints |
| **Rate Limiting** | Login: 5 attempts/15min, Reset: 3 requests/hour |
| **Account Lockout** | 5 failed attempts → 30 min lock |
| **Email Verification** | Required after registration |
| **Token Storage** | Secure storage (not localStorage) |
| **CORS** | Configured allowed origins |
| **Input Sanitization** | All inputs validated & sanitized |

---

## ERROR CODES REFERENCE

| **Error Code** | **Description** | **HTTP Status** |
|----------------|-----------------|-----------------|
| `VALIDATION_ERROR` | Input validation failed | 400 |
| `INVALID_CREDENTIALS` | Wrong email/password | 401 |
| `ACCOUNT_LOCKED` | Account temporarily locked | 403 |
| `ACCOUNT_DISABLED` | Account permanently disabled | 403 |
| `EMAIL_EXISTS` | Email already registered | 409 |
| `INVALID_RESET_TOKEN` | Reset token invalid/expired | 401 |
| `RATE_LIMIT` | Too many requests | 429 |
| `TOKEN_EXPIRED` | JWT token expired | 401 |
| `INVALID_REFRESH_TOKEN` | Refresh token invalid | 401 |

---

## API BASE URLs

| **Environment** | **Base URL** |
|-----------------|--------------|
| Development | `http://localhost:3000/api/v1` |
| Staging | `https://staging-api.verigo.app/api/v1` |
| Production | `https://api.verigo.app/api/v1` |

---

## AUTHENTICATION FLOW SUMMARY

```
┌─────────────┐
│ Registration│ → Email Verification → Login → JWT Token → Protected Resources
└─────────────┘

┌──────────────┐
│Forgot Password│ → Reset Token (Email) → Reset Password → Login
└──────────────┘

┌─────────────┐
│   Login     │ → Access Token (1hr) + Refresh Token (7 days)
└─────────────┘      ↓
                 Token Expires
                      ↓
              Refresh Token → New Access Token
```

---

**Quick Reference Version:** 1.0  
**Last Updated:** 2024-01-15






