# VERIGO - AUTHENTICATION API SPECIFICATION
## Login, Registration & Password Reset APIs

---

## 1. USER REGISTRATION API

| **Field** | **Details** |
|-----------|-------------|
| **Endpoint** | `/api/v1/auth/register` |
| **Method** | `POST` |
| **Content-Type** | `application/json` |
| **Authentication** | Not Required |

### Request Body Schema

| **Field** | **Type** | **Required** | **Validation Rules** | **Description** |
|-----------|----------|--------------|----------------------|-----------------|
| `email` | string | Yes | Valid email format, unique | User email address |
| `password` | string | Yes | Min 8 chars, 1 uppercase, 1 lowercase, 1 number, 1 special char | User password |
| `fullName` | string | Yes | Min 2 chars, max 100 chars | User's full name |
| `phoneNumber` | string | Optional | Valid phone format (E.164) | User phone number |
| `role` | string | Yes | Enum: `GUARD`, `RESIDENT`, `ADMIN` | User role in system |

### Request Example
```json
{
  "email": "guard@example.com",
  "password": "SecurePass123!",
  "fullName": "John Doe",
  "phoneNumber": "+1234567890",
  "role": "GUARD"
}
```

### Response Schema

| **Status Code** | **Response Body** | **Description** |
|-----------------|-------------------|-----------------|
| `201 Created` | Success response (see below) | Registration successful |
| `400 Bad Request` | Error response (see below) | Validation error |
| `409 Conflict` | Error response | Email already exists |
| `500 Internal Server Error` | Error response | Server error |

### Success Response (201)
```json
{
  "success": true,
  "message": "User registered successfully",
  "data": {
    "userId": "uuid-1234-5678",
    "email": "guard@example.com",
    "fullName": "John Doe",
    "role": "GUARD",
    "emailVerified": false,
    "createdAt": "2024-01-15T10:30:00Z"
  }
}
```

### Error Response (400/409)
```json
{
  "success": false,
  "message": "Validation failed",
  "errors": [
    {
      "field": "email",
      "message": "Email is already registered"
    },
    {
      "field": "password",
      "message": "Password must contain at least 8 characters"
    }
  ]
}
```

---

## 2. USER LOGIN API

| **Field** | **Details** |
|-----------|-------------|
| **Endpoint** | `/api/v1/auth/login` |
| **Method** | `POST` |
| **Content-Type** | `application/json` |
| **Authentication** | Not Required |

### Request Body Schema

| **Field** | **Type** | **Required** | **Validation Rules** | **Description** |
|-----------|----------|--------------|----------------------|-----------------|
| `email` | string | Yes | Valid email format | User email address |
| `password` | string | Yes | Non-empty | User password |
| `rememberMe` | boolean | Optional | Default: `false` | Extend session duration |

### Request Example
```json
{
  "email": "guard@example.com",
  "password": "SecurePass123!",
  "rememberMe": true
}
```

### Response Schema

| **Status Code** | **Response Body** | **Description** |
|-----------------|-------------------|-----------------|
| `200 OK` | Success response (see below) | Login successful |
| `401 Unauthorized` | Error response | Invalid credentials |
| `403 Forbidden` | Error response | Account disabled/locked |
| `429 Too Many Requests` | Error response | Too many login attempts |
| `500 Internal Server Error` | Error response | Server error |

### Success Response (200)
```json
{
  "success": true,
  "message": "Login successful",
  "data": {
    "token": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...",
    "refreshToken": "refresh_token_abc123...",
    "expiresIn": 3600,
    "user": {
      "userId": "uuid-1234-5678",
      "email": "guard@example.com",
      "fullName": "John Doe",
      "role": "GUARD",
      "emailVerified": true,
      "lastLogin": "2024-01-15T10:30:00Z"
    }
  }
}
```

### Error Response (401)
```json
{
  "success": false,
  "message": "Invalid email or password",
  "errorCode": "INVALID_CREDENTIALS"
}
```

### Error Response (403)
```json
{
  "success": false,
  "message": "Account is locked. Please contact administrator",
  "errorCode": "ACCOUNT_LOCKED"
}
```

---

## 3. FORGOT PASSWORD API (Request Reset)

| **Field** | **Details** |
|-----------|-------------|
| **Endpoint** | `/api/v1/auth/forgot-password` |
| **Method** | `POST` |
| **Content-Type** | `application/json` |
| **Authentication** | Not Required |

### Request Body Schema

| **Field** | **Type** | **Required** | **Validation Rules** | **Description** |
|-----------|----------|--------------|----------------------|-----------------|
| `email` | string | Yes | Valid email format | User email address |

### Request Example
```json
{
  "email": "guard@example.com"
}
```

### Response Schema

| **Status Code** | **Response Body** | **Description** |
|-----------------|-------------------|-----------------|
| `200 OK` | Success response (see below) | Reset email sent (always returns 200 for security) |
| `400 Bad Request` | Error response | Invalid email format |
| `429 Too Many Requests` | Error response | Too many reset requests |
| `500 Internal Server Error` | Error response | Server error |

### Success Response (200)
```json
{
  "success": true,
  "message": "If the email exists, a password reset link has been sent",
  "data": {
    "email": "guard@example.com",
    "resetTokenExpiry": "2024-01-15T11:30:00Z"
  }
}
```

**Note:** Always returns success message even if email doesn't exist (security best practice)

### Error Response (400)
```json
{
  "success": false,
  "message": "Invalid email format",
  "errorCode": "VALIDATION_ERROR"
}
```

---

## 4. RESET PASSWORD API (With Token)

| **Field** | **Details** |
|-----------|-------------|
| **Endpoint** | `/api/v1/auth/reset-password` |
| **Method** | `POST` |
| **Content-Type** | `application/json` |
| **Authentication** | Not Required (uses reset token) |

### Request Body Schema

| **Field** | **Type** | **Required** | **Validation Rules** | **Description** |
|-----------|----------|--------------|----------------------|-----------------|
| `token` | string | Yes | Valid reset token | Password reset token from email |
| `newPassword` | string | Yes | Min 8 chars, 1 uppercase, 1 lowercase, 1 number, 1 special char | New password |
| `confirmPassword` | string | Yes | Must match `newPassword` | Password confirmation |

### Request Example
```json
{
  "token": "reset_token_abc123xyz...",
  "newPassword": "NewSecurePass123!",
  "confirmPassword": "NewSecurePass123!"
}
```

### Response Schema

| **Status Code** | **Response Body** | **Description** |
|-----------------|-------------------|-----------------|
| `200 OK` | Success response (see below) | Password reset successful |
| `400 Bad Request` | Error response | Invalid token or validation error |
| `401 Unauthorized` | Error response | Token expired or invalid |
| `500 Internal Server Error` | Error response | Server error |

### Success Response (200)
```json
{
  "success": true,
  "message": "Password reset successful",
  "data": {
    "userId": "uuid-1234-5678",
    "passwordResetAt": "2024-01-15T10:35:00Z"
  }
}
```

### Error Response (400/401)
```json
{
  "success": false,
  "message": "Invalid or expired reset token",
  "errorCode": "INVALID_RESET_TOKEN"
}
```

---

## 5. VERIFY RESET TOKEN API (Optional - Validate Token Before Reset)

| **Field** | **Details** |
|-----------|-------------|
| **Endpoint** | `/api/v1/auth/verify-reset-token` |
| **Method** | `POST` |
| **Content-Type** | `application/json` |
| **Authentication** | Not Required |

### Request Body Schema

| **Field** | **Type** | **Required** | **Description** |
|-----------|----------|--------------|-----------------|
| `token` | string | Yes | Reset token to verify |

### Response Schema

| **Status Code** | **Response Body** | **Description** |
|-----------------|-------------------|-----------------|
| `200 OK` | Token is valid | Token verified |
| `401 Unauthorized` | Token invalid/expired | Token cannot be used |

### Success Response (200)
```json
{
  "success": true,
  "message": "Token is valid",
  "data": {
    "email": "guard@example.com",
    "expiresAt": "2024-01-15T11:30:00Z"
  }
}
```

---

## 6. REFRESH TOKEN API

| **Field** | **Details** |
|-----------|-------------|
| **Endpoint** | `/api/v1/auth/refresh-token` |
| **Method** | `POST` |
| **Content-Type** | `application/json` |
| **Authentication** | Not Required (uses refresh token) |

### Request Body Schema

| **Field** | **Type** | **Required** | **Description** |
|-----------|----------|--------------|-----------------|
| `refreshToken` | string | Yes | Valid refresh token |

### Response Schema

| **Status Code** | **Response Body** | **Description** |
|-----------------|-------------------|-----------------|
| `200 OK` | New tokens | Token refreshed |
| `401 Unauthorized` | Invalid refresh token | Token expired/invalid |

### Success Response (200)
```json
{
  "success": true,
  "message": "Token refreshed",
  "data": {
    "token": "new_jwt_token...",
    "refreshToken": "new_refresh_token...",
    "expiresIn": 3600
  }
}
```

---

## 7. LOGOUT API

| **Field** | **Details** |
|-----------|-------------|
| **Endpoint** | `/api/v1/auth/logout` |
| **Method** | `POST` |
| **Content-Type** | `application/json` |
| **Authentication** | Required (Bearer Token) |

### Request Headers

| **Header** | **Type** | **Required** | **Description** |
|------------|----------|--------------|-----------------|
| `Authorization` | string | Yes | `Bearer <token>` |

### Request Body Schema

| **Field** | **Type** | **Required** | **Description** |
|-----------|----------|--------------|-----------------|
| `refreshToken` | string | Optional | Refresh token to invalidate |

### Response Schema

| **Status Code** | **Response Body** | **Description** |
|-----------------|-------------------|-----------------|
| `200 OK` | Success message | Logout successful |
| `401 Unauthorized` | Error response | Invalid token |

### Success Response (200)
```json
{
  "success": true,
  "message": "Logged out successfully"
}
```

---

## COMMON ERROR RESPONSE FORMAT

All error responses follow this structure:

```json
{
  "success": false,
  "message": "Human-readable error message",
  "errorCode": "ERROR_CODE",
  "errors": [
    {
      "field": "fieldName",
      "message": "Field-specific error message"
    }
  ],
  "timestamp": "2024-01-15T10:30:00Z"
}
```

---

## SECURITY REQUIREMENTS

| **Requirement** | **Implementation** |
|-----------------|---------------------|
| **Password Hashing** | Use bcrypt with salt rounds ≥ 10 |
| **JWT Tokens** | HS256 or RS256, expiry: 1 hour (access), 7 days (refresh) |
| **HTTPS** | All endpoints must use HTTPS/TLS |
| **Rate Limiting** | Max 5 login attempts per 15 min, 3 reset requests per hour |
| **Token Storage** | Secure storage (not localStorage on web) |
| **CORS** | Configure allowed origins |
| **Input Validation** | Sanitize all inputs, prevent SQL injection |
| **Email Verification** | Send verification email on registration |
| **Account Lockout** | Lock after 5 failed login attempts for 30 minutes |

---

## STATUS CODE SUMMARY

| **Code** | **Usage** |
|----------|-----------|
| `200 OK` | Successful request |
| `201 Created` | Resource created (registration) |
| `400 Bad Request` | Validation errors, bad input |
| `401 Unauthorized` | Invalid credentials, expired token |
| `403 Forbidden` | Account locked/disabled |
| `409 Conflict` | Email already exists |
| `429 Too Many Requests` | Rate limit exceeded |
| `500 Internal Server Error` | Server error |

---

## API BASE URL

- **Development:** `http://localhost:3000/api/v1`
- **Production:** `https://api.verigo.app/api/v1`

---

## AUTHENTICATION FLOW DIAGRAM

```
Registration → Email Verification → Login → JWT Token → Access Protected Resources
                ↓
         Forgot Password → Reset Token → Reset Password → Login
```

---

**Document Version:** 1.0  
**Last Updated:** 2024-01-15  
**API Version:** v1






