# VERIGO - TWO-APP ARCHITECTURE PLAN
## Separate Apps for Residents and Guards

---

## OVERVIEW

This document outlines the plan for creating **two separate Flutter applications**:
1. **VeriGo Resident App** - For residents to manage their visitors
2. **VeriGo Guard App** - For guards to check in/out visitors

Both apps will share the same backend API but have completely separate user experiences.

---

## ARCHITECTURE COMPARISON

### Current Approach (Single App with Role Switching)
```
Single Flutter App
├── Role Switcher (Guard/Resident)
├── Shared UI Components
├── Conditional Features Based on Role
└── Single Codebase
```

**Pros:**
- ✅ Single codebase to maintain
- ✅ Shared components and logic
- ✅ Easier to develop initially
- ✅ Smaller app size

**Cons:**
- ❌ UI complexity (conditional rendering)
- ❌ Security risk (role switching in same app)
- ❌ Larger app size (includes unused features)
- ❌ Confusing UX (users see features they can't use)
- ❌ Harder to customize per role
- ❌ App store listing confusion

### Proposed Approach (Two Separate Apps)
```
VeriGo Resident App          VeriGo Guard App
├── Resident-specific UI     ├── Guard-specific UI
├── Visitor History           ├── Check-in/Check-out
├── Profile Management        ├── Face Recognition
├── Notifications             ├── Number Plate Scan
└── Resident Features Only    └── Guard Features Only
```

**Pros:**
- ✅ Cleaner, focused UI per role
- ✅ Better security (no role switching)
- ✅ Smaller app size per app
- ✅ Better UX (only relevant features)
- ✅ Easier to customize per role
- ✅ Separate app store listings
- ✅ Independent versioning
- ✅ Better analytics per user type

**Cons:**
- ❌ Two codebases to maintain
- ❌ Code duplication (can be minimized with shared packages)
- ❌ More complex deployment
- ❌ Initial development time

---

## RECOMMENDED ARCHITECTURE

### Option 1: Two Separate Apps with Shared Package (Recommended)

```
verigo-project/
├── packages/
│   ├── verigo_shared/          # Shared code package
│   │   ├── lib/
│   │   │   ├── models/         # Shared models (Visitor, User, etc.)
│   │   │   ├── services/       # API services, auth
│   │   │   ├── utils/          # Shared utilities
│   │   │   └── widgets/        # Shared widgets
│   │   └── pubspec.yaml
│   └── verigo_ui/              # Shared UI components
│       ├── lib/
│       │   ├── theme/         # Theme configuration
│       │   ├── components/    # Reusable UI components
│       │   └── constants/     # Colors, sizes, etc.
│       └── pubspec.yaml
├── apps/
│   ├── verigo_resident/       # Resident App
│   │   ├── lib/
│   │   │   ├── screens/       # Resident-specific screens
│   │   │   ├── providers/     # Resident-specific state
│   │   │   └── main.dart
│   │   └── pubspec.yaml
│   └── verigo_guard/          # Guard App
│       ├── lib/
│       │   ├── screens/       # Guard-specific screens
│       │   ├── providers/     # Guard-specific state
│       │   └── main.dart
│       └── pubspec.yaml
└── pubspec.yaml               # Root workspace
```

**Benefits:**
- Shared business logic and models
- Shared API services
- Shared UI components
- Minimal code duplication
- Independent app development

---

## DETAILED APP SPECIFICATIONS

### 1. VERIGO RESIDENT APP 📱

#### Purpose
Allow residents to:
- View their visitor history
- Receive visitor notifications
- Manage their profile
- View upcoming expected visitors (if enabled)

#### Key Features

**Authentication & Onboarding**
- Login screen
- Registration screen (with society code)
- Email verification
- Forgot password
- Profile setup

**Dashboard**
- Welcome message with resident name
- Quick stats:
  - Total visitors this month
  - Active visitors (currently in building)
  - Upcoming expected visitors
- Recent visitor cards
- Quick actions

**Visitor Management**
- Visitor history list
  - Filter by date range
  - Filter by status (checked-in, checked-out)
  - Search by visitor name
- Visitor detail view
  - Visitor information
  - Check-in/check-out times
  - Visitor photo (if available)
  - Purpose of visit
- Expected visitors (if feature enabled)
  - Add expected visitor
  - View upcoming visitors
  - Cancel expected visitor

**Notifications**
- Push notifications for:
  - Visitor check-in
  - Visitor check-out
  - System announcements
- Notification history
- Notification settings

**Profile**
- View/edit profile
  - Name, email, phone
  - Apartment number
  - Building name
- Change password
- Logout
- Delete account (with confirmation)

**Settings**
- Notification preferences
- Language selection
- Theme (light/dark)
- About/Help
- Contact support
- Terms & Privacy

#### Screens Structure
```
Resident App
├── Auth/
│   ├── LoginScreen
│   ├── RegisterScreen
│   ├── ForgotPasswordScreen
│   └── EmailVerificationScreen
├── Dashboard/
│   └── ResidentDashboardScreen
├── Visitors/
│   ├── VisitorHistoryScreen
│   ├── VisitorDetailScreen
│   └── ExpectedVisitorsScreen (optional)
├── Notifications/
│   ├── NotificationsScreen
│   └── NotificationSettingsScreen
├── Profile/
│   ├── ProfileScreen
│   ├── EditProfileScreen
│   └── ChangePasswordScreen
└── Settings/
    └── SettingsScreen
```

#### Design Considerations
- **Color Scheme**: Calm, residential colors (greens, blues)
- **Icons**: Home, people, notifications
- **Navigation**: Bottom navigation bar
- **Focus**: Read-only, information display
- **UX**: Simple, intuitive, minimal actions

---

### 2. VERIGO GUARD APP 📱

#### Purpose
Allow guards to:
- Check in visitors
- Check out visitors
- Identify visitors using face recognition
- Scan number plates
- View active visitors
- Manage visitor records

#### Key Features

**Authentication & Onboarding**
- Login screen
- Forgot password
- First-time setup (if needed)
- Shift selection (if multiple shifts)

**Dashboard**
- Welcome message with guard name
- Real-time stats:
  - Active visitors count
  - Today's check-ins
  - Today's check-outs
  - Weekly activity chart
- Quick actions:
  - New Check-in (prominent button)
  - View Active Visitors
  - Face Identify
- Recent visitors list

**Visitor Check-in**
- Check-in form:
  - Full Name (required)
  - Company (required)
  - Purpose (required)
  - Host Name (required, searchable)
  - Phone Number (required)
- Optional features:
  - Capture face image
  - Scan number plate
- Submit check-in
- Success confirmation

**Visitor Check-out**
- Active visitors list
- Quick check-out button
- Bulk check-out (optional)
- Check-out confirmation

**Face Recognition**
- Capture face image
- Match against stored visitor faces
- Display matched visitors
- Quick check-out from matches

**Number Plate Detection**
- Camera view for number plate
- OCR text recognition
- Manual correction option
- Save to visitor record

**Visitor Management**
- Active visitors list
  - Real-time updates
  - Filter by host
  - Search by name
- Visitor detail view
  - Full information
  - Face image
  - Number plate
  - Check-in/check-out times
  - Check-out action
- Visitor history
  - All visitors (checked-in and checked-out)
  - Filter by date
  - Search functionality

**Profile**
- View profile
  - Name, email, phone
  - Badge ID
  - Shift schedule
- Change password
- Logout

**Settings**
- Camera settings
- Face recognition settings
- Notification preferences
- About/Help
- Contact support

#### Screens Structure
```
Guard App
├── Auth/
│   ├── LoginScreen
│   └── ForgotPasswordScreen
├── Dashboard/
│   └── GuardDashboardScreen
├── Check-in/
│   ├── CheckInScreen
│   ├── FaceCaptureScreen
│   └── NumberPlateScreen
├── Visitors/
│   ├── ActiveVisitorsScreen
│   ├── VisitorHistoryScreen
│   └── VisitorDetailScreen
├── Face Recognition/
│   └── FaceMatchScreen
├── Profile/
│   ├── ProfileScreen
│   └── ChangePasswordScreen
└── Settings/
    └── SettingsScreen
```

#### Design Considerations
- **Color Scheme**: Professional, action-oriented (blues, greens for actions)
- **Icons**: Security, camera, people, check-in/out
- **Navigation**: Bottom navigation or drawer
- **Focus**: Quick actions, efficiency
- **UX**: Fast, streamlined, camera-first

---

## SHARED PACKAGE STRUCTURE

### verigo_shared Package

```dart
lib/
├── models/
│   ├── user.dart              # User model
│   ├── visitor.dart           # Visitor model
│   ├── society.dart           # Society model
│   └── api_response.dart     # API response wrapper
├── services/
│   ├── api_service.dart       # Base API service
│   ├── auth_service.dart      # Authentication service
│   ├── visitor_service.dart   # Visitor API calls
│   ├── user_service.dart      # User API calls
│   └── society_service.dart   # Society API calls
├── utils/
│   ├── validators.dart        # Form validators
│   ├── date_formatters.dart  # Date formatting
│   └── constants.dart         # App constants
└── widgets/
    ├── loading_indicator.dart
    ├── error_widget.dart
    └── empty_state.dart
```

### verigo_ui Package

```dart
lib/
├── theme/
│   ├── app_theme.dart        # Theme configuration
│   ├── colors.dart           # Color schemes
│   └── text_styles.dart      # Text styles
├── components/
│   ├── buttons/
│   │   ├── primary_button.dart
│   │   └── secondary_button.dart
│   ├── inputs/
│   │   ├── text_field.dart
│   │   └── search_field.dart
│   ├── cards/
│   │   ├── visitor_card.dart
│   │   └── stat_card.dart
│   └── navigation/
│       └── app_drawer.dart
└── constants/
    ├── sizes.dart
    └── spacing.dart
```

---

## IMPLEMENTATION PLAN

### Phase 1: Setup & Shared Package (Week 1-2)

**Tasks:**
1. Create project structure
   - Set up monorepo/workspace
   - Create shared package
   - Create UI package
   - Create resident app
   - Create guard app

2. Set up shared package
   - Define models (User, Visitor, Society)
   - Create API service base class
   - Create authentication service
   - Set up error handling

3. Set up UI package
   - Define theme
   - Create base components
   - Set up color schemes

**Deliverables:**
- ✅ Project structure
- ✅ Shared package with models and services
- ✅ UI package with theme and components

---

### Phase 2: Guard App Development (Week 3-5)

**Tasks:**
1. Authentication
   - Login screen
   - Forgot password
   - Token management

2. Dashboard
   - Stats display
   - Quick actions
   - Recent visitors

3. Check-in Flow
   - Check-in form
   - Face capture integration
   - Number plate detection
   - API integration

4. Visitor Management
   - Active visitors list
   - Visitor detail view
   - Check-out functionality

5. Face Recognition
   - Face capture
   - Face matching
   - Match results display

**Deliverables:**
- ✅ Complete Guard App
- ✅ All guard features functional
- ✅ API integration complete

---

### Phase 3: Resident App Development (Week 6-8)

**Tasks:**
1. Authentication
   - Login screen
   - Registration screen (with society code)
   - Email verification
   - Forgot password

2. Dashboard
   - Welcome screen
   - Stats display
   - Recent visitors

3. Visitor History
   - Visitor list
   - Filters and search
   - Visitor detail view

4. Notifications
   - Notification list
   - Push notification setup
   - Notification settings

5. Profile & Settings
   - Profile management
   - Settings screen
   - Logout

**Deliverables:**
- ✅ Complete Resident App
- ✅ All resident features functional
- ✅ API integration complete

---

### Phase 4: Testing & Polish (Week 9-10)

**Tasks:**
1. Testing
   - Unit tests
   - Integration tests
   - UI tests
   - Manual testing

2. Polish
   - UI/UX improvements
   - Performance optimization
   - Bug fixes
   - Accessibility

3. Documentation
   - User guides
   - Developer documentation
   - API documentation

**Deliverables:**
- ✅ Tested apps
- ✅ Polished UI/UX
- ✅ Documentation

---

## TECHNICAL CONSIDERATIONS

### State Management
- **Recommended**: Riverpod or Provider
- Shared state in shared package
- App-specific state in respective apps

### API Integration
- Single backend API
- Role-based endpoints
- JWT token authentication
- Token refresh mechanism

### Data Storage
- **Local**: SharedPreferences or Hive
- **Remote**: Backend API
- **Caching**: For offline support (optional)

### Push Notifications
- Firebase Cloud Messaging (FCM)
- Different notification types per app
- Deep linking support

### Camera & Image Processing
- **Guard App**: Heavy camera usage
  - Face capture
  - Number plate scanning
- **Resident App**: Minimal (profile photo only)

### Offline Support
- **Guard App**: Critical (check-in must work offline)
  - Queue check-ins when offline
  - Sync when online
- **Resident App**: Optional (mostly read-only)

### App Store Deployment
- **Resident App**: 
  - Package name: `com.verigo.resident`
  - App name: "VeriGo Resident"
  - Category: Lifestyle/Utilities
  
- **Guard App**:
  - Package name: `com.verigo.guard`
  - App name: "VeriGo Guard"
  - Category: Business/Productivity

---

## SECURITY CONSIDERATIONS

### Role Enforcement
- Backend validates role on every API call
- Apps only show features for their role
- No role switching in apps
- Token contains role information

### API Security
- Role-based access control (RBAC)
- Society-scoped data access
- JWT token validation
- Rate limiting per role

### Data Privacy
- Residents only see their own visitors
- Guards only see their society's visitors
- No cross-society data access
- Encrypted data transmission

---

## MIGRATION FROM SINGLE APP

### Current State
- Single app with role switching
- Shared codebase
- Conditional UI based on role

### Migration Steps

1. **Extract Shared Code**
   - Move models to shared package
   - Move services to shared package
   - Move utilities to shared package

2. **Create Guard App**
   - Copy guard-specific screens
   - Remove resident-specific code
   - Update navigation
   - Test guard features

3. **Create Resident App**
   - Create resident-specific screens
   - Implement resident features
   - Update navigation
   - Test resident features

4. **Update Backend**
   - Ensure role validation
   - Update API documentation
   - Test with both apps

5. **Deploy**
   - Deploy Guard App
   - Deploy Resident App
   - Update documentation
   - Notify users

---

## COST & RESOURCE ESTIMATION

### Development Time
- **Shared Package**: 2 weeks
- **Guard App**: 3 weeks
- **Resident App**: 3 weeks
- **Testing & Polish**: 2 weeks
- **Total**: ~10 weeks (2.5 months)

### Team Requirements
- 1-2 Flutter developers
- 1 Backend developer (for API updates)
- 1 UI/UX designer (optional)
- 1 QA tester

### Maintenance
- Two codebases to maintain
- Shared package updates affect both
- Independent versioning
- Separate app store updates

---

## RECOMMENDATION

**✅ Recommended: Two Separate Apps**

**Reasons:**
1. **Better Security**: No role switching, clearer access control
2. **Better UX**: Focused experience per user type
3. **Better Performance**: Smaller apps, faster loading
4. **Better Scalability**: Independent development and deployment
5. **Better User Experience**: Users only see relevant features

**With Shared Package:**
- Minimize code duplication
- Shared business logic
- Shared API services
- Shared UI components
- Easier maintenance

---

## ALTERNATIVE: SINGLE APP WITH DEEP ROLE SEPARATION

If two apps are not feasible, consider:

### Single App with Role-Based Routing
- Different entry points based on role
- Completely separate navigation trees
- Role determined at login
- No role switching UI
- Conditional feature loading

**Implementation:**
```dart
// After login, route based on role
if (user.role == 'GUARD') {
  Navigator.pushReplacementNamed(context, '/guard-dashboard');
} else if (user.role == 'RESIDENT') {
  Navigator.pushReplacementNamed(context, '/resident-dashboard');
}
```

**Pros:**
- Single codebase
- Single deployment
- Shared components

**Cons:**
- Still includes unused code
- Larger app size
- More complex navigation

---

## NEXT STEPS

1. **Decision**: Choose architecture (two apps vs single app)
2. **Planning**: Create detailed task breakdown
3. **Setup**: Create project structure
4. **Development**: Start with shared package
5. **Iterate**: Build Guard App first (more complex)
6. **Complete**: Build Resident App
7. **Test**: Comprehensive testing
8. **Deploy**: App store deployment

---

**Document Version:** 1.0  
**Last Updated:** 2026-01-26  
**Status:** Architecture Plan
