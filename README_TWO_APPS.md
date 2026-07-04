# VeriGo - Two App Structure

This project contains two separate Flutter applications:

## 📱 Apps

### 1. VeriGo Resident App (`verigo_frontend/verigo_resident/`)
- **Purpose**: For residents to view their visitor history and manage their profile
- **Main Entry**: `verigo_frontend/verigo_resident/lib/main.dart`
- **Color Scheme**: Green (#10B981)
- **Key Features**:
  - View visitor history
  - Receive notifications
  - Profile management
  - Dashboard with stats

### 2. VeriGo Guard App (`verigo_frontend/verigo_guard/`)
- **Purpose**: For guards to check in/out visitors and manage visitor records
- **Main Entry**: `verigo_frontend/verigo_guard/lib/main.dart`
- **Color Scheme**: Blue (#2563EB)
- **Key Features**:
  - Check-in/check-out visitors
  - Face recognition
  - Number plate scanning
  - Active visitors management

## 🏗️ Project Structure

```
first_app/
├── verigo_frontend/          # All VeriGo frontend modules
│   ├── verigo_resident/      # Resident App
│   │   ├── lib/
│   │   │   ├── main.dart     # Resident app entry point
│   │   │   ├── screens/      # UI screens
│   │   │   ├── providers/   # State management
│   │   │   └── ...
│   │   └── pubspec.yaml
│   │
│   └── verigo_guard/         # Guard App
│       ├── lib/
│       │   ├── main.dart     # Guard app entry point
│       │   ├── screens/     # UI screens
│       │   ├── providers/   # State management
│       │   └── ...
│       └── pubspec.yaml
```

## 🚀 Running the Apps

### Run Resident App
```bash
cd verigo_frontend\verigo_resident
flutter pub get
flutter run
```

### Run Guard App
```bash
cd verigo_frontend\verigo_guard
flutter pub get
flutter run
```

## 📝 Current Status

### ✅ Completed
- Project structure created
- Main entry points for both apps
- Basic authentication providers
- Login screens for both apps
- Dashboard screens for both apps
- Basic visitor providers

### 🚧 TODO
- [ ] Implement API services
- [ ] Add registration screen (resident app)
- [ ] Add check-in screen (guard app)
- [ ] Add face recognition (guard app)
- [ ] Add number plate scanning (guard app)
- [ ] Add visitor history screens
- [ ] Add profile screens
- [ ] Add settings screens
- [ ] Implement backend API integration
- [ ] Add push notifications
- [ ] Add offline support

## 🎨 Design Differences

### Resident App
- **Theme**: Calm, residential (green colors)
- **Focus**: Information display, read-only
- **Navigation**: Bottom navigation bar
- **Icons**: Home, people, notifications

### Guard App
- **Theme**: Professional, action-oriented (blue colors)
- **Focus**: Quick actions, efficiency
- **Navigation**: Bottom navigation bar
- **Icons**: Security, camera, people, check-in/out

## 🔐 Authentication

Both apps use separate `AuthProvider` instances:
- **Resident App**: Supports login and registration
- **Guard App**: Supports login only (guards are created by admins)

## 📦 Dependencies

### Resident App
- `provider`: State management
- `intl`: Date formatting

### Guard App
- `provider`: State management
- `intl`: Date formatting
- `camera`: Camera functionality
- `google_mlkit_text_recognition`: Number plate OCR
- `image`: Image processing
- `path_provider`: File system access

## 🔄 Next Steps

1. **Set up shared package** (optional) for common code
2. **Implement API services** for backend integration
3. **Add remaining screens** for both apps
4. **Implement features** specific to each app
5. **Add testing** for both apps
6. **Deploy** to app stores

---

**Note**: These are separate apps that can be developed and deployed independently. They share the same backend API but have completely separate user experiences.
