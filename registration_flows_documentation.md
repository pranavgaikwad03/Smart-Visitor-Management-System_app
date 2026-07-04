# VERIGO - REGISTRATION FLOWS DOCUMENTATION

## Overview
This document explains how registration should work for each user type in the VeriGo visitor management system. The system uses a **multi-tenant architecture** where Societies (organizations) register first, and then all users belong to a society.

---

## USER TYPES & REGISTRATION METHODS

### 0. SOCIETIES 🏢 (Organization Registration - First Step)

**Status:** Societies must register first before any users can be added

**What is a Society?**
- Housing Society / Apartment Complex
- Residential Community
- Office Building
- Gated Community
- Any organization that needs visitor management

**Registration Methods:**

#### Option A: Self-Registration (Public)
**Endpoint:** `POST /api/v1/societies/register`

**Who can register:**
- Anyone representing a society/organization
- Public registration endpoint
- No authentication required

**Registration Flow:**
1. Society representative visits society registration page
2. Fills form:
   - Society Name (unique)
   - Email (primary contact email, unique)
   - Password (for society admin account)
   - Full Name (of primary contact)
   - Phone Number
   - Address (full address of society)
   - City
   - State/Province
   - Country
   - Postal Code
   - Number of Units/Apartments (optional)
   - Number of Buildings (optional)
   - Registration Number (optional, for legal entities)
3. Submits registration
4. System creates:
   - Society record
   - First Admin account (society admin) with email provided
   - Society gets unique `societyId`
5. Email verification sent to primary contact
6. Society admin clicks link to verify email
7. Society activated
8. Society admin can now log in and manage the society

**Request Example:**
```json
{
  "societyName": "Sunset Apartments",
  "email": "admin@sunsetapartments.com",
  "password": "SecurePass123!",
  "fullName": "John Manager",
  "phoneNumber": "+1234567890",
  "address": "123 Main Street",
  "city": "Mumbai",
  "state": "Maharashtra",
  "country": "India",
  "postalCode": "400001",
  "numberOfUnits": 200,
  "numberOfBuildings": 5,
  "registrationNumber": "REG-12345"
}
```

**Response Example:**
```json
{
  "success": true,
  "message": "Society registered successfully",
  "data": {
    "societyId": "soc-uuid-1234",
    "societyName": "Sunset Apartments",
    "status": "PENDING_VERIFICATION",
    "adminAccount": {
      "userId": "user-uuid-5678",
      "email": "admin@sunsetapartments.com",
      "role": "ADMIN",
      "isSocietyAdmin": true
    },
    "createdAt": "2026-01-26T10:30:00Z"
  }
}
```

**Security:**
- Email verification required before society activation
- Password must meet complexity requirements
- Rate limiting: 5 society registrations per IP per day
- Society name must be unique globally
- Society email must be unique globally

#### Option B: Super Admin-Created (Manual Approval)
**Endpoint:** `POST /api/v1/admin/societies/create` (Super Admin Auth Required)

**Who can create:**
- Super Admin only
- For manual approval workflow

**Registration Flow:**
1. Society representative submits registration request
2. Super Admin reviews application
3. Super Admin creates society via admin panel
4. System creates society and admin account
5. Invitation email sent to society admin
6. Society admin sets password and activates account

**Use Case:** When you want to manually verify societies before activation

**Society Statuses:**
- `PENDING_VERIFICATION`: Awaiting email verification
- `ACTIVE`: Fully activated and operational
- `SUSPENDED`: Temporarily disabled by Super Admin
- `INACTIVE`: Deactivated

**Society Admin (First Admin):**
- Automatically created during society registration
- Has `isSocietyAdmin: true` flag
- Full admin permissions for that society
- Can create other admins, guards, and manage residents
- Cannot delete the society (only Super Admin can)

**Society Features:**
- Unique `societyId` for data isolation
- Custom branding (logo, colors) - optional
- Custom settings (visitor policies, check-in rules)
- All users (residents, guards, admins) belong to a society
- All visitors are associated with a society
- Complete data isolation between societies

**Multi-Tenant Architecture:**
```
Super Admin (Platform Level)
    ↓
Societies (Tenants)
    ↓
Society Admin (First Admin)
    ↓
Admins, Guards, Residents (Society Users)
    ↓
Visitors (Society Data)
```

---

### 1. VISITORS ❌ (No Registration)
**Status:** Visitors do NOT register or have accounts

**How it works:**
- Visitors are checked in by guards during visits
- No login credentials needed
- Data is captured during check-in:
  - Full Name
  - Company
  - Purpose of Visit
  - Host Name (resident they're visiting)
  - Phone Number
  - Face Image (optional)
  - Number Plate (optional)
- Visitors are temporary records, not system users

**Check-in Flow:**
```
Guard → Check-in Screen → Fill Visitor Form → Capture Face (optional) → 
Scan Number Plate (optional) → Submit → Visitor Record Created
```

---

### 2. RESIDENTS ✅ (Self-Registration or Admin-Created)

**Important:** Residents must belong to a Society. They register with a `societyId` or `societyCode`.

#### Option A: Self-Registration (Recommended)
**Endpoint:** `POST /api/v1/auth/register`

**Who can register:**
- Anyone with a valid email
- Must provide society code or select society
- Public registration endpoint

**Registration Flow:**
1. Resident visits registration page
2. Enters Society Code (provided by society admin) OR selects society from list
3. Fills form:
   - Society Code (if not selected from list)
   - Email (unique within society)
   - Password (min 8 chars, complexity rules)
   - Full Name
   - Phone Number (optional)
   - Apartment/Unit Number (required)
   - Building Name (optional)
4. Submits with `role: "RESIDENT"`
5. System validates society code and assigns resident to society
6. System sends email verification link
7. Resident clicks link to verify email
8. Account activated
9. Resident can now log in

**Request Example:**
```json
{
  "societyCode": "SUNSET-2024",
  "email": "resident@example.com",
  "password": "SecurePass123!",
  "fullName": "Jane Smith",
  "phoneNumber": "+1234567890",
  "role": "RESIDENT",
  "apartmentNumber": "A-101",
  "buildingName": "Building A"
}
```

**Society Code:**
- Unique code for each society (e.g., "SUNSET-2024")
- Generated automatically when society is created
- Can be customized by society admin
- Used to link residents to correct society
- Prevents residents from joining wrong society

**Security:**
- Email verification required before login
- Password must meet complexity requirements
- Rate limiting: 3 registrations per IP per hour

#### Option B: Admin-Created (Alternative)
**Endpoint:** `POST /api/v1/admin/users/create` (Admin Auth Required)

**Who can create:**
- Society Admins (for their society only)
- Super Admin (for any society)

**Registration Flow:**
1. Admin creates resident account via admin panel
2. Admin selects society (if Super Admin) or uses their own society
3. Fills resident details:
   - Email (unique within society)
   - Full Name
   - Phone Number
   - Apartment Number
   - Building Name
4. System generates temporary password
5. Invitation email sent to resident
6. Resident clicks link, sets new password
7. Account activated and linked to society

**Use Case:** When you want to control who can register (e.g., verified residents only)

**Note:** Admin can only create residents for their own society (unless Super Admin)

---

### 3. GUARDS 🔒 (Admin-Created Only)

**Endpoint:** `POST /api/v1/admin/users/create` (Admin Auth Required)

**Who can create:**
- Society Admins (for their society only)
- Super Admin (for any society)

**Registration Flow:**
1. Admin creates guard account via admin panel
2. Admin selects society (if Super Admin) or uses their own society
3. Fills form:
   - Email (unique within society)
   - Full Name
   - Phone Number
   - Badge/Employee ID (optional)
   - Shift Schedule (optional)
4. System generates temporary password
5. Invitation email sent to guard
6. Guard clicks link, sets new password
7. Account activated with `role: "GUARD"` and linked to society
8. Guard can now log in and check in visitors for their society

**Request Example (Admin Panel):**
```json
{
  "email": "guard@example.com",
  "fullName": "John Doe",
  "phoneNumber": "+1234567890",
  "role": "GUARD",
  "badgeId": "G-001",
  "shiftSchedule": "Morning (6 AM - 2 PM)"
}
```

**Security:**
- Guards CANNOT self-register
- Only admins can create guard accounts
- Temporary password expires in 24 hours
- Guard must change password on first login

**Why Admin-Only?**
- Security: Prevents unauthorized guard accounts
- Control: Ensures only verified guards can access system
- Accountability: Admin knows who has guard access

---

### 4. ADMINS 👑 (Society Admin or Super Admin-Created)

**Endpoint:** `POST /api/v1/admin/users/create-admin` (Admin Auth Required)

**Who can create:**
- **Society Admin** (for their society only)
- **Super Admin** (for any society)

**Registration Flow:**
1. Admin creates admin account via admin panel
2. Admin selects society (if Super Admin) or uses their own society
3. Fills form:
   - Email (unique within society)
   - Full Name
   - Phone Number
   - Permission Level (optional):
     - `FULL_ADMIN`: All permissions for the society
     - `LIMITED_ADMIN`: Restricted permissions
4. System generates temporary password
5. Invitation email sent to new admin
6. Admin clicks link, sets new password
7. Account activated with `role: "ADMIN"` and linked to society
8. Admin can now access admin panel for their society

**Note:** 
- Society Admin can create other admins for their society
- Regular admins cannot create other admins (unless they are Society Admin)
- Super Admin can create admins for any society

**Request Example (Super Admin Panel):**
```json
{
  "email": "admin@example.com",
  "fullName": "Admin User",
  "phoneNumber": "+1234567890",
  "role": "ADMIN",
  "permissionLevel": "FULL_ADMIN"
}
```

**Security:**
- Admins CANNOT self-register
- Only Super Admin can create admin accounts
- Temporary password expires in 12 hours
- Admin must change password on first login
- MFA recommended for admin accounts

**Admin Permissions:**
- Create/edit/delete residents
- Create/edit/delete guards
- View all visitors
- Manage visitor records
- Access reports and analytics
- System configuration (if FULL_ADMIN)

---

### 5. SUPER ADMIN 🏛️ (System Initialization Only)

**Status:** One specific admin with ultimate authority

**How it's created:**
- Created during system initialization
- Hardcoded or seeded in database
- Cannot be created via API
- Cannot be deleted or demoted

**Initial Setup:**
```sql
-- Database seed/migration
INSERT INTO users (
  email, 
  password_hash, 
  full_name, 
  role, 
  is_super_admin,
  created_at
) VALUES (
  'superadmin@verigo.app',
  '$2b$10$...', -- Hashed password
  'Super Administrator',
  'ADMIN',
  true,
  NOW()
);
```

**Super Admin Features:**
- ✅ Create/delete societies
- ✅ Create/delete admins (for any society)
- ✅ Create/delete guards (for any society)
- ✅ Create/delete residents (for any society)
- ✅ Full system configuration
- ✅ Access all audit logs (across all societies)
- ✅ Manage all permissions
- ✅ System backup/restore
- ✅ Cannot be deleted or demoted
- ✅ Bypass all restrictions
- ✅ View/manage all societies
- ✅ Suspend/activate societies

**Security:**
- Strong password required (min 16 chars recommended)
- MFA mandatory
- Separate login endpoint or flag: `isSuperAdmin: true`
- All actions logged
- Alert on any Super Admin login

**Super Admin Identification:**
```json
{
  "userId": "uuid",
  "email": "superadmin@verigo.app",
  "fullName": "Super Administrator",
  "role": "ADMIN",
  "isSuperAdmin": true,
  "permissions": ["*"] // All permissions
}
```

---

## REGISTRATION ENDPOINTS SUMMARY

| Entity Type | Endpoint | Auth Required | Who Can Register |
|-------------|----------|---------------|------------------|
| **Society** | `/api/v1/societies/register` | No | Anyone (self-registration) |
| **Society** | `/api/v1/admin/societies/create` | Super Admin | Super Admin only |
| **Resident** | `/api/v1/auth/register` | No | Anyone (with society code) |
| **Resident** | `/api/v1/admin/users/create` | Admin | Society Admin (for their society) |
| **Guard** | `/api/v1/admin/users/create` | Admin | Society Admin (for their society) |
| **Admin** | `/api/v1/admin/users/create-admin` | Admin | Society Admin (for their society) |
| **Super Admin** | System initialization | N/A | Database seed only |
| **Visitor** | N/A | N/A | No registration (check-in only) |

---

## REGISTRATION FLOW DIAGRAMS

### Society Registration Flow
```
Society Rep → Society Registration Page → Fill Form → Submit → 
Society Created + First Admin Account Created → 
Email Verification Sent → Click Link → Society Activated → 
Society Admin Can Login
```

### Resident Self-Registration Flow
```
Resident → Registration Page → Enter Society Code → Fill Form → 
Submit → Linked to Society → Email Verification Sent → 
Click Link → Account Activated → Login
```

### Guard Registration Flow (Admin-Created)
```
Society Admin → Admin Panel → Create Guard → Fill Form → 
Submit → Temporary Password Generated → Invitation Email Sent → 
Guard Clicks Link → Set Password → Account Activated → Login
```

### Admin Registration Flow (Society Admin-Created)
```
Society Admin → Admin Panel → Create Admin → Fill Form → 
Submit → Temporary Password Generated → Invitation Email Sent → 
Admin Clicks Link → Set Password → Account Activated → 
Admin Panel Access Granted (for that society)
```

---

## SECURITY CONSIDERATIONS

### Password Requirements
- Minimum 8 characters
- At least 1 uppercase letter
- At least 1 lowercase letter
- At least 1 number
- At least 1 special character

### Email Verification
- Required for all self-registrations
- Verification link expires in 24 hours
- Resend verification available (rate limited)

### Temporary Passwords
- Generated for admin-created accounts
- Expires in 12-24 hours
- Must be changed on first login
- Cannot be reused

### Rate Limiting
- Self-registration: 3 per IP per hour
- Admin-created accounts: No limit (admin-controlled)
- Email verification resend: 3 per hour

### Account Approval (Optional)
- For self-registration, can require admin approval
- Admin reviews and approves/rejects registrations
- Approval email sent to resident

---

## ADMIN PANEL REGISTRATION FEATURES

### User Management Screen
- List all users (residents, guards, admins)
- Filter by role
- Search by name/email
- Create new user button
- Edit/delete user actions

### Create User Form (Admin Panel)
- Role selector (Resident/Guard/Admin)
- Email input
- Full Name input
- Phone Number input
- Additional fields based on role:
  - Resident: Apartment Number, Building Name
  - Guard: Badge ID, Shift Schedule
  - Admin: Permission Level
- "Send Invitation Email" checkbox
- Submit button

### Super Admin Features
- Society management screen
- Create/delete societies
- View all societies
- Suspend/activate societies
- Additional "Create Admin" button (for any society)
- Admin permission level selector
- View all admins list (across all societies)
- Delete admin capability (except self)
- Super Admin indicator badge
- Cross-society analytics and reports

### Society Admin Features
- Society settings management
- Create admins, guards, residents (for their society only)
- View all users in their society
- Manage society code
- Customize society branding (if enabled)
- Society-specific reports and analytics

---

## IMPLEMENTATION CHECKLIST

### Backend
- [ ] Society registration endpoint
- [ ] Society management endpoints (create, update, delete, suspend)
- [ ] Society code generation and validation
- [ ] Multi-tenant data isolation
- [ ] Registration endpoint for residents (with society code)
- [ ] Admin user creation endpoint (society-scoped)
- [ ] Super admin user creation endpoint
- [ ] Email verification system
- [ ] Temporary password generation
- [ ] Invitation email sending
- [ ] Password reset on first login
- [ ] Role-based access control (with society scope)
- [ ] Super admin flag/check
- [ ] Society admin flag/check
- [ ] Rate limiting
- [ ] Input validation
- [ ] Audit logging (with society context)

### Frontend
- [ ] Society registration page
- [ ] Society code input/selection in resident registration
- [ ] Resident registration page (with society code)
- [ ] Admin panel user management screen (society-scoped)
- [ ] Create user form (admin panel, society-scoped)
- [ ] Create admin form (society admin)
- [ ] Society management screen (super admin)
- [ ] User list with filters (society-scoped)
- [ ] Email verification page
- [ ] Set password page (for invitations)
- [ ] Role-based UI restrictions
- [ ] Society selector (for super admin)

### Database
- [ ] Societies table:
  - `society_id` (UUID, primary key)
  - `society_name` (unique)
  - `society_code` (unique)
  - `email` (primary contact)
  - `address`, `city`, `state`, `country`, `postal_code`
  - `status` (PENDING_VERIFICATION, ACTIVE, SUSPENDED, INACTIVE)
  - `created_at`, `updated_at`
- [ ] Users table with:
  - `user_id` (UUID, primary key)
  - `society_id` (foreign key to societies)
  - `role` (RESIDENT, GUARD, ADMIN)
  - `is_super_admin` boolean field
  - `is_society_admin` boolean field
  - `email` (unique within society, not globally)
  - `email_verified` boolean field
  - `temporary_password` field
  - `password_changed_at` timestamp
  - `apartment_number` (for residents)
  - `building_name` (for residents)
- [ ] Unique constraint on `(society_id, email)` for users
- [ ] Unique constraint on `society_name` and `society_code` for societies
- [ ] Index on `society_id` in users table
- [ ] Index on `role` field
- [ ] Index on `society_code` for fast lookups

---

## EXAMPLE API CALLS

### Society Registration
```http
POST /api/v1/societies/register
Content-Type: application/json

{
  "societyName": "Sunset Apartments",
  "email": "admin@sunsetapartments.com",
  "password": "SecurePass123!",
  "fullName": "John Manager",
  "phoneNumber": "+1234567890",
  "address": "123 Main Street",
  "city": "Mumbai",
  "state": "Maharashtra",
  "country": "India",
  "postalCode": "400001",
  "numberOfUnits": 200,
  "numberOfBuildings": 5
}
```

### Resident Self-Registration
```http
POST /api/v1/auth/register
Content-Type: application/json

{
  "societyCode": "SUNSET-2024",
  "email": "resident@example.com",
  "password": "SecurePass123!",
  "fullName": "Jane Smith",
  "phoneNumber": "+1234567890",
  "role": "RESIDENT",
  "apartmentNumber": "A-101",
  "buildingName": "Building A"
}
```

### Society Admin Creates Guard
```http
POST /api/v1/admin/users/create
Authorization: Bearer <society_admin_token>
Content-Type: application/json

{
  "email": "guard@example.com",
  "fullName": "John Doe",
  "phoneNumber": "+1234567890",
  "role": "GUARD",
  "badgeId": "G-001"
}
```
Note: `societyId` is automatically taken from the admin's token

### Society Admin Creates Admin
```http
POST /api/v1/admin/users/create-admin
Authorization: Bearer <society_admin_token>
Content-Type: application/json

{
  "email": "admin@example.com",
  "fullName": "Admin User",
  "phoneNumber": "+1234567890",
  "role": "ADMIN",
  "permissionLevel": "FULL_ADMIN"
}
```

### Super Admin Creates Society
```http
POST /api/v1/admin/societies/create
Authorization: Bearer <super_admin_token>
Content-Type: application/json

{
  "societyName": "Green Valley Complex",
  "email": "admin@greenvalley.com",
  "fullName": "Manager Name",
  "phoneNumber": "+1234567890",
  "address": "456 Park Avenue",
  "city": "Delhi",
  "state": "Delhi",
  "country": "India",
  "postalCode": "110001"
}
```

---

---

## MULTI-TENANT ARCHITECTURE OVERVIEW

### Data Isolation
- Each society has complete data isolation
- Users can only see data from their society
- Visitors are linked to a society
- All queries are scoped by `societyId`
- Super Admin can access all societies

### Society Code System
- Each society gets a unique code (e.g., "SUNSET-2024")
- Generated automatically: `{SOCIETY_NAME}-{YEAR}` or custom
- Used during resident registration to link to correct society
- Prevents residents from joining wrong society
- Can be regenerated by Society Admin if compromised

### Hierarchy
```
Platform (VeriGo)
├── Super Admin (1)
└── Societies (Multiple)
    ├── Society Admin (1 per society, auto-created)
    ├── Admins (Multiple, created by Society Admin)
    ├── Guards (Multiple, created by Society Admin)
    ├── Residents (Multiple, self-register or admin-created)
    └── Visitors (Multiple, checked in by guards)
```

### Access Control
- **Super Admin**: Access to all societies and all data
- **Society Admin**: Full access to their society only
- **Admin**: Limited access to their society (based on permission level)
- **Guard**: Can check in visitors for their society only
- **Resident**: Can view their own visitor history (if enabled)

---

**Document Version:** 2.0  
**Last Updated:** 2026-01-26  
**Status:** Specification Document (Updated with Society Registration)
