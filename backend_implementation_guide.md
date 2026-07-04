# VeriGo Backend Implementation Guide

## Overview
This guide provides comprehensive backend options for the VeriGo Visitor Management System.

## Current App Features (to be backed by backend)
- ✅ Visitor check-in/check-out
- ✅ Face capture and matching
- ✅ Dashboard statistics
- ✅ Role-based access (Guard/Resident)
- ⚠️ Currently in-memory storage (needs persistence)

---

## Option 1: Firebase (Recommended for Quick Start)

### Why Firebase?
- ✅ Fastest to implement
- ✅ Real-time synchronization
- ✅ Built-in authentication
- ✅ Cloud Storage for images
- ✅ Free tier available
- ✅ Good Flutter integration

### Implementation Steps

#### 1. Setup Firebase Project
```bash
# Install Firebase CLI
npm install -g firebase-tools

# Login
firebase login

# Initialize project
firebase init
```

#### 2. Flutter Dependencies
Add to `pubspec.yaml`:
```yaml
dependencies:
  firebase_core: ^2.24.2
  firebase_auth: ^4.15.3
  cloud_firestore: ^4.13.6
  firebase_storage: ^11.5.6
  firebase_analytics: ^10.7.4
```

#### 3. Database Schema (Firestore)

**Collections:**
- `visitors` - Visitor records
- `users` - App users (guards/residents)
- `settings` - App configuration

**Visitor Document Structure:**
```json
{
  "id": "visitor_123",
  "fullName": "John Doe",
  "company": "Acme Corp",
  "purpose": "Meeting",
  "hostName": "Jane Smith",
  "phoneNumber": "+1234567890",
  "checkInTime": "2026-01-24T10:30:00Z",
  "checkOutTime": null,
  "faceImageUrl": "gs://bucket/faces/visitor_123.jpg",
  "createdBy": "guard_user_id",
  "createdAt": "2026-01-24T10:30:00Z"
}
```

#### 4. API Endpoints (Cloud Functions)

```javascript
// functions/index.js
const functions = require('firebase-functions');
const admin = require('firebase-admin');
admin.initializeApp();

// Check-in visitor
exports.checkInVisitor = functions.https.onCall(async (data, context) => {
  if (!context.auth) {
    throw new functions.https.HttpsError('unauthenticated', 'Must be logged in');
  }
  
  const visitor = {
    ...data,
    checkInTime: admin.firestore.FieldValue.serverTimestamp(),
    createdBy: context.auth.uid,
    createdAt: admin.firestore.FieldValue.serverTimestamp(),
  };
  
  const docRef = await admin.firestore().collection('visitors').add(visitor);
  return { id: docRef.id, ...visitor };
});

// Check-out visitor
exports.checkOutVisitor = functions.https.onCall(async (data, context) => {
  const { visitorId } = data;
  await admin.firestore().collection('visitors').doc(visitorId).update({
    checkOutTime: admin.firestore.FieldValue.serverTimestamp(),
  });
  return { success: true };
});

// Get visitors
exports.getVisitors = functions.https.onCall(async (data, context) => {
  const snapshot = await admin.firestore()
    .collection('visitors')
    .orderBy('checkInTime', 'desc')
    .get();
  
  return snapshot.docs.map(doc => ({ id: doc.id, ...doc.data() }));
});
```

#### 5. Image Upload (Firebase Storage)

```dart
// In Flutter app
Future<String> uploadFaceImage(File imageFile, String visitorId) async {
  final ref = FirebaseStorage.instance
      .ref()
      .child('faces')
      .child('$visitorId.jpg');
  
  await ref.putFile(imageFile);
  return await ref.getDownloadURL();
}
```

---

## Option 2: Supabase (PostgreSQL-based)

### Why Supabase?
- ✅ Open-source Firebase alternative
- ✅ PostgreSQL database (more powerful queries)
- ✅ Built-in authentication
- ✅ Real-time subscriptions
- ✅ Row-level security
- ✅ Free tier available

### Implementation Steps

#### 1. Setup Supabase Project
1. Go to https://supabase.com
2. Create new project
3. Get API keys from Settings > API

#### 2. Flutter Dependencies
```yaml
dependencies:
  supabase_flutter: ^2.0.0
```

#### 3. Database Schema (PostgreSQL)

```sql
-- Visitors table
CREATE TABLE visitors (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  full_name TEXT NOT NULL,
  company TEXT NOT NULL,
  purpose TEXT NOT NULL,
  host_name TEXT NOT NULL,
  phone_number TEXT NOT NULL,
  check_in_time TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  check_out_time TIMESTAMPTZ,
  face_image_url TEXT,
  created_by UUID REFERENCES auth.users(id),
  created_at TIMESTAMPTZ DEFAULT NOW()
);

-- Indexes
CREATE INDEX idx_visitors_check_in_time ON visitors(check_in_time DESC);
CREATE INDEX idx_visitors_check_out_time ON visitors(check_out_time);
CREATE INDEX idx_visitors_created_by ON visitors(created_by);

-- Row-level security
ALTER TABLE visitors ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Users can view all visitors"
  ON visitors FOR SELECT
  USING (true);

CREATE POLICY "Guards can insert visitors"
  ON visitors FOR INSERT
  WITH CHECK (
    EXISTS (
      SELECT 1 FROM user_roles
      WHERE user_id = auth.uid() AND role = 'guard'
    )
  );
```

#### 4. API Usage (Supabase Client)

```dart
// Initialize
await Supabase.initialize(
  url: 'YOUR_SUPABASE_URL',
  anonKey: 'YOUR_ANON_KEY',
);

// Check-in visitor
Future<Map<String, dynamic>> checkInVisitor(Visitor visitor) async {
  final response = await Supabase.instance.client
      .from('visitors')
      .insert({
        'full_name': visitor.fullName,
        'company': visitor.company,
        'purpose': visitor.purpose,
        'host_name': visitor.hostName,
        'phone_number': visitor.phoneNumber,
        'face_image_url': visitor.faceImagePath,
      })
      .select()
      .single();
  
  return response;
}

// Get visitors with real-time
Stream<List<Map<String, dynamic>>> watchVisitors() {
  return Supabase.instance.client
      .from('visitors')
      .stream(primaryKey: ['id'])
      .order('check_in_time', ascending: false);
}
```

---

## Option 3: Custom REST API (Node.js + Express)

### Why Custom API?
- ✅ Full control
- ✅ Custom business logic
- ✅ Can use any database
- ✅ Better for enterprise

### Project Structure
```
backend/
├── src/
│   ├── controllers/
│   │   ├── visitorController.js
│   │   └── authController.js
│   ├── models/
│   │   └── Visitor.js
│   ├── routes/
│   │   ├── visitors.js
│   │   └── auth.js
│   ├── middleware/
│   │   ├── auth.js
│   │   └── upload.js
│   ├── config/
│   │   └── database.js
│   └── server.js
├── package.json
└── .env
```

### Implementation

#### 1. Package.json
```json
{
  "name": "verigo-backend",
  "version": "1.0.0",
  "dependencies": {
    "express": "^4.18.2",
    "mongoose": "^7.5.0",
    "jsonwebtoken": "^9.0.2",
    "multer": "^1.4.5-lts.1",
    "bcryptjs": "^2.4.3",
    "cors": "^2.8.5",
    "dotenv": "^16.3.1"
  }
}
```

#### 2. Visitor Model (MongoDB)
```javascript
// models/Visitor.js
const mongoose = require('mongoose');

const visitorSchema = new mongoose.Schema({
  fullName: { type: String, required: true },
  company: { type: String, required: true },
  purpose: { type: String, required: true },
  hostName: { type: String, required: true },
  phoneNumber: { type: String, required: true },
  checkInTime: { type: Date, default: Date.now },
  checkOutTime: { type: Date, default: null },
  faceImageUrl: { type: String, default: null },
  createdBy: { type: mongoose.Schema.Types.ObjectId, ref: 'User' }
}, { timestamps: true });

module.exports = mongoose.model('Visitor', visitorSchema);
```

#### 3. API Routes
```javascript
// routes/visitors.js
const express = require('express');
const router = express.Router();
const Visitor = require('../models/Visitor');
const { authenticate } = require('../middleware/auth');

// Check-in visitor
router.post('/checkin', authenticate, async (req, res) => {
  try {
    const visitor = new Visitor({
      ...req.body,
      createdBy: req.user.id
    });
    await visitor.save();
    res.status(201).json(visitor);
  } catch (error) {
    res.status(400).json({ error: error.message });
  }
});

// Get all visitors
router.get('/', authenticate, async (req, res) => {
  try {
    const visitors = await Visitor.find()
      .sort({ checkInTime: -1 })
      .populate('createdBy', 'name');
    res.json(visitors);
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
});

// Check-out visitor
router.patch('/:id/checkout', authenticate, async (req, res) => {
  try {
    const visitor = await Visitor.findByIdAndUpdate(
      req.params.id,
      { checkOutTime: new Date() },
      { new: true }
    );
    res.json(visitor);
  } catch (error) {
    res.status(400).json({ error: error.message });
  }
});

module.exports = router;
```

#### 4. Server Setup
```javascript
// server.js
const express = require('express');
const mongoose = require('mongoose');
const cors = require('cors');
require('dotenv').config();

const app = express();
app.use(cors());
app.use(express.json());

// Database connection
mongoose.connect(process.env.MONGODB_URI);

// Routes
app.use('/api/visitors', require('./routes/visitors'));
app.use('/api/auth', require('./routes/auth'));

const PORT = process.env.PORT || 3000;
app.listen(PORT, () => {
  console.log(`Server running on port ${PORT}`);
});
```

---

## Option 4: Python + FastAPI (Alternative)

### Why FastAPI?
- ✅ Modern Python framework
- ✅ Automatic API documentation
- ✅ Type hints
- ✅ Great for ML/AI (face recognition)

### Implementation

#### 1. Dependencies
```txt
fastapi==0.104.1
uvicorn==0.24.0
sqlalchemy==2.0.23
pydantic==2.5.0
python-jose[cryptography]==3.3.0
python-multipart==0.0.6
pillow==10.1.0
```

#### 2. Database Model
```python
# models.py
from sqlalchemy import Column, String, DateTime, Integer
from sqlalchemy.ext.declarative import declarative_base

Base = declarative_base()

class Visitor(Base):
    __tablename__ = "visitors"
    
    id = Column(Integer, primary_key=True, index=True)
    full_name = Column(String, nullable=False)
    company = Column(String, nullable=False)
    purpose = Column(String, nullable=False)
    host_name = Column(String, nullable=False)
    phone_number = Column(String, nullable=False)
    check_in_time = Column(DateTime, nullable=False)
    check_out_time = Column(DateTime, nullable=True)
    face_image_url = Column(String, nullable=True)
```

#### 3. API Endpoints
```python
# main.py
from fastapi import FastAPI, UploadFile, File
from typing import List

app = FastAPI()

@app.post("/api/visitors/checkin")
async def check_in_visitor(visitor: VisitorCreate):
    # Create visitor record
    db_visitor = Visitor(**visitor.dict())
    db.add(db_visitor)
    db.commit()
    return db_visitor

@app.get("/api/visitors", response_model=List[VisitorResponse])
async def get_visitors():
    return db.query(Visitor).order_by(Visitor.check_in_time.desc()).all()

@app.post("/api/visitors/{visitor_id}/checkout")
async def check_out_visitor(visitor_id: int):
    visitor = db.query(Visitor).filter(Visitor.id == visitor_id).first()
    visitor.check_out_time = datetime.now()
    db.commit()
    return visitor
```

---

## Comparison Table

| Feature | Firebase | Supabase | Custom Node.js | Custom Python |
|---------|----------|----------|----------------|---------------|
| **Setup Time** | ⭐⭐⭐⭐⭐ | ⭐⭐⭐⭐ | ⭐⭐ | ⭐⭐ |
| **Cost (Free Tier)** | Generous | Generous | Self-hosted | Self-hosted |
| **Real-time** | ✅ Built-in | ✅ Built-in | ⚠️ Need Socket.io | ⚠️ Need WebSockets |
| **Database** | NoSQL (Firestore) | PostgreSQL | Any | Any |
| **Authentication** | ✅ Built-in | ✅ Built-in | ⚠️ Custom | ⚠️ Custom |
| **Image Storage** | ✅ Cloud Storage | ✅ Storage | ⚠️ Need S3/Cloudinary | ⚠️ Need S3/Cloudinary |
| **Scalability** | ✅ Auto | ✅ Good | ⚠️ Manual | ⚠️ Manual |
| **Custom Logic** | ⚠️ Cloud Functions | ⚠️ Edge Functions | ✅ Full Control | ✅ Full Control |
| **Face Recognition** | ⚠️ External API | ⚠️ External API | ✅ Can integrate ML | ✅✅ Great for ML |

---

## Recommended Implementation Path

### Phase 1: MVP (Week 1-2)
1. **Start with Firebase** for fastest implementation
2. Set up Firestore for visitor data
3. Implement basic CRUD operations
4. Add image upload to Firebase Storage

### Phase 2: Enhancement (Week 3-4)
1. Add authentication (Firebase Auth)
2. Implement role-based access control
3. Add real-time updates
4. Set up analytics

### Phase 3: Advanced (Month 2+)
1. Consider migrating to Supabase for better queries
2. Add advanced face recognition (AWS Rekognition/Azure Face API)
3. Implement reporting and analytics
4. Add multi-tenant support if needed

---

## Flutter Integration Example

### Firebase Integration
```dart
// services/visitor_service.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';

class VisitorService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseStorage _storage = FirebaseStorage.instance;

  // Check-in visitor
  Future<String> checkInVisitor(Visitor visitor) async {
    final docRef = await _firestore.collection('visitors').add({
      'fullName': visitor.fullName,
      'company': visitor.company,
      'purpose': visitor.purpose,
      'hostName': visitor.hostName,
      'phoneNumber': visitor.phoneNumber,
      'checkInTime': FieldValue.serverTimestamp(),
      'checkOutTime': null,
      'faceImageUrl': visitor.faceImagePath,
    });
    return docRef.id;
  }

  // Get visitors stream (real-time)
  Stream<List<Visitor>> watchVisitors() {
    return _firestore
        .collection('visitors')
        .orderBy('checkInTime', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => Visitor.fromFirestore(doc))
            .toList());
  }

  // Upload face image
  Future<String> uploadFaceImage(File imageFile, String visitorId) async {
    final ref = _storage.ref().child('faces/$visitorId.jpg');
    await ref.putFile(imageFile);
    return await ref.getDownloadURL();
  }
}
```

---

## Next Steps

1. **Choose your backend** based on requirements
2. **Set up the project** following the guide above
3. **Update Flutter app** to use backend API
4. **Test thoroughly** before deployment
5. **Deploy** to production (Firebase/Supabase auto, or AWS/Heroku for custom)

---

## Additional Resources

- [Firebase Flutter Docs](https://firebase.flutter.dev/)
- [Supabase Flutter Docs](https://supabase.com/docs/guides/flutter)
- [REST API Best Practices](https://restfulapi.net/)
- [JWT Authentication Guide](https://jwt.io/introduction)
