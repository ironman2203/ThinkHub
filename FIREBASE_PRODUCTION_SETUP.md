# Firebase Production Setup Guide

## 🎯 Your New Firebase Project

- **Project Name**: huub
- **Project ID**: huub-45b08
- **Project Number**: 547604690656

## 📋 Step-by-Step Setup Instructions

### 1. Reconfigure Firebase for New Project (5 minutes)

Since you now have a new Firebase project, you need to update your app configuration:

#### Option A: Manual Update (Recommended if CLI doesn't work)

1. Download new `google-services.json` for Android:

   - Go to Firebase Console → Project Settings
   - Under "Your apps" → Android app
   - Download `google-services.json`
   - Replace: `android/app/google-services.json`

2. Download new `GoogleService-Info.plist` for iOS:

   - Same location, iOS app tab
   - Download and replace: `ios/Runner/GoogleService-Info.plist`

3. Update `lib/firebase_options.dart`:
   - Run: `dart pub global activate flutterfire_cli`
   - Then: `flutterfire configure --project=huub-45b08`
   - Or manually update API keys and IDs from Firebase Console

#### Option B: Use FlutterFire CLI (if Firebase CLI is installed)

```bash
# Install Firebase CLI first
npm install -g firebase-tools

# Then reconfigure
flutterfire configure --project=huub-45b08
```

---

### 2. Create Firestore Database (3 minutes)

1. Go to [Firebase Console](https://console.firebase.google.com/project/huub-45b08)
2. Click **Build → Firestore Database**
3. Click **Create database**
4. **Important**: Select **"Start in production mode"** (not test mode!)
5. Choose region: **us-central1** (or closest to your users)
6. Click **Enable**

---

### 3. Deploy Firestore Security Rules (2 minutes)

The production-ready rules have been created in `firestore.rules`. Deploy them:

#### Option A: Firebase Console (Quick)

1. Go to **Firestore Database → Rules** tab
2. Copy content from `firestore.rules` file
3. Paste and click **Publish**

#### Option B: Firebase CLI (Recommended)

```bash
firebase login
firebase use huub-45b08
firebase deploy --only firestore:rules
```

**What these rules do:**

- ✅ Users can only read/write their own data
- ✅ Group members can access group content
- ✅ Task assignees and group members can manage tasks
- ✅ Only authenticated users can access data
- ✅ Validation on required fields and data structure
- ✅ Protection against unauthorized access

---

### 4. Enable Firebase Storage (3 minutes)

1. Go to **Build → Storage**
2. Click **Get Started**
3. **Important**: Select **"Start in production mode"**
4. Same region as Firestore (us-central1)
5. Click **Done**

---

### 5. Deploy Storage Security Rules (2 minutes)

The production-ready rules have been created in `storage.rules`. Deploy them:

#### Option A: Firebase Console

1. Go to **Storage → Rules** tab
2. Copy content from `storage.rules` file
3. Paste and click **Publish**

#### Option B: Firebase CLI

```bash
firebase deploy --only storage
```

**What these rules do:**

- ✅ Users can only upload to their own folders
- ✅ File type validation (only images and documents)
- ✅ File size limits (10MB max)
- ✅ Group members can access shared resources
- ✅ Protection against malicious uploads

---

### 6. Enable Authentication (3 minutes)

1. Go to **Build → Authentication**
2. Click **Get Started**
3. Enable sign-in methods:

#### Email/Password:

- Click **Email/Password**
- Toggle **Enable**
- Save

#### Google Sign-In:

- Click **Google**
- Toggle **Enable**
- Support email: `easinarafat.bn@gmail.com`
- **IMPORTANT**: Add SHA-1 fingerprint in Project Settings → Your apps
- SHA-1: `7C:33:00:7E:99:5B:98:77:73:40:0D:04:85:DE:2A:C6:DB:17:96:AD`
- Download updated `google-services.json` after adding SHA-1
- Save

#### Phone Number Sign-In (NEW):

- Click **Phone**
- Toggle **Enable**
- **Optional**: Set SMS region policy (Settings page) to restrict regions
- Add test phone numbers in **Phone numbers for testing** (e.g., +1 650-555-3434 with code 654321)
- Save

**Important for Phone & Google Auth:**

- SHA-1: `7C:33:00:7E:99:5B:98:77:73:40:0D:04:85:DE:2A:C6:DB:17:96:AD`
- SHA-256: `F2:71:0B:DF:93:1E:96:36:94:E6:BC:EA:67:14:7E:4A:7F:D0:2E:CB:62:D7:87:CF:C2:E4:04:2E:E7:AA:2F:7A`

---

### 7. Configure Google Maps API (5 minutes)

You already have an API key: `AIzaSyCq1DBxSiFurQwhUsZTMYk_K29_uZdFGJg`

#### Set API Restrictions:

1. Go to [Google Cloud Console](https://console.cloud.google.com/apis/credentials)
2. Select project: `huub-45b08` (or project-547604690656)
3. Click on your API key
4. Under **API restrictions**:
   - Select **Restrict key**
   - Enable these APIs:
     - ✅ Maps SDK for Android
     - ✅ Maps SDK for iOS
     - ✅ Maps JavaScript API
     - ✅ Places API
     - ✅ Geocoding API
     - ✅ Directions API
5. Under **Application restrictions**:
   - **Android**: Add your app's package name and SHA-1
   - **iOS**: Add your iOS bundle identifier
   - **HTTP referrers**: Add your domain for web
6. Click **Save**

#### Update Your App:

Add to your `.env` or run with:

```bash
flutter run --dart-define=MAPS_API_KEY=AIzaSyCq1DBxSiFurQwhUsZTMYk_K29_uZdFGJg
```

---

### 8. Firebase Cloud Messaging (Optional - Already Enabled)

You already have FCM configured:

- ✅ FCM API (V1) is enabled
- ✅ Sender ID: 547604690656
- ✅ Web Push Certificate generated

To send notifications, use the Firebase Admin SDK or FCM API v1.

---

## 🔒 Security Checklist

### Production Mode ✅

- [x] Firestore starts in production mode (not test mode)
- [x] Storage starts in production mode (not test mode)
- [x] Security rules deployed and active

### Authentication ✅

- [x] Only authenticated users can access data
- [x] Users can only access their own data
- [x] Group-based access control implemented

### File Uploads ✅

- [x] File type validation (images, documents only)
- [x] File size limits (10MB max)
- [x] Users can only upload to allowed paths

### API Keys ✅

- [x] Google Maps API key restricted by API and app
- [x] Firebase API keys configured per platform

---

## 🚀 Test Your Setup

### 1. Test Authentication:

```bash
flutter run
# Try signing up with email
# Try signing in with Google
```

### 2. Test Firestore:

- Create a user profile → Check Firestore Console
- Create a group → Verify in database
- Try accessing another user's data → Should fail

### 3. Test Storage:

- Upload a profile picture
- Try uploading a large file → Should fail (10MB limit)
- Try uploading invalid file type → Should fail

### 4. Test Maps:

- Go to Meetups screen
- Location picker should work
- Map should display correctly

---

## 📊 Firebase vs Old Configuration

| Feature        | Old (thinkhub-2bad9) | New (huub-45b08)     |
| -------------- | -------------------- | -------------------- |
| Project ID     | thinkhub-2bad9       | huub-45b08           |
| Firestore      | Test mode (insecure) | Production mode ✅   |
| Storage        | Test mode (insecure) | Production mode ✅   |
| Security Rules | Basic/missing        | Complete & secure ✅ |
| Auth           | Not configured       | Email + Google ✅    |
| API Keys       | Not restricted       | Restricted ✅        |

---

## 🛠 Useful Commands

### Deploy all Firebase resources:

```bash
firebase deploy
```

### Deploy only specific services:

```bash
firebase deploy --only firestore:rules
firebase deploy --only storage
```

### Test security rules locally:

```bash
firebase emulators:start
```

### View Firebase logs:

```bash
firebase functions:log
```

---

## 🎉 You're Production Ready!

After completing these steps:

- ✅ Your app is secure with production-mode security rules
- ✅ User data is protected with proper authentication
- ✅ File uploads are validated and restricted
- ✅ API keys are properly restricted
- ✅ All Firebase services are configured correctly

**Your app is now ready for production deployment!** 🚀
