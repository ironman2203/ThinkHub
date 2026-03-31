# ThinkHub - API Requirements & Setup

## 📋 Required APIs (4 Total)

### 1. 🔥 Firebase (Free Tier Available)

**Required Services:**

- Firebase Authentication (Email + Google Sign-In)
- Cloud Firestore (Database)
- Firebase Storage (File uploads)

**Setup:**

1. Go to https://console.firebase.google.com
2. Create new project: "ThinkHub"
3. Add Android/iOS apps
4. Enable services:
   - Authentication → Email/Password + Google
   - Firestore Database → Production mode
   - Storage → Default bucket

**Cost:** Free tier includes:

- 50K reads/day
- 20K writes/day
- 1GB storage
- Perfect for development & small production

---

### 2. 🗺️ Google Maps API (Required for Meet-Ups)

**Required APIs:**

- Maps SDK for Android
- Maps SDK for iOS
- Geocoding API (convert addresses to coordinates)
- Places API (optional - for location search suggestions)

**Setup:**

1. Go to https://console.cloud.google.com
2. Create/Select project
3. Enable APIs:
   - Maps SDK for Android
   - Maps SDK for iOS
   - Geocoding API
   - (Optional) Places API
4. Create API Key
5. Restrict API key to your app

**Cost:**

- $200 free credit/month
- Maps loads: $7 per 1,000 loads
- Geocoding: $5 per 1,000 requests
- Free tier covers ~28,000 map loads/month

**Where Used in ThinkHub:**

- Meet-Ups screen (map view)
- Group workspace Meet-Ups tab
- Location picker when creating meetups
- Directions to meetup location

---

### 3. 🤖 Google Gemini API (For AI Features)

**API:** Gemini Flash 1.5
**Endpoint:** `https://generativelanguage.googleapis.com/v1beta`

**Setup:**

1. Go to https://makersuite.google.com/app/apikey
   OR https://aistudio.google.com/apikey
2. Create API key
3. Select "Gemini Flash 1.5" model

**Cost:**

- **Gemini Flash 1.5**: FREE up to 15 requests/minute
- Input: Free up to 1M tokens/month
- Output: Free up to 1M tokens/month
- Perfect for your use case!

**Where Used in ThinkHub:**

- AI Insights generation
- Smart greetings
- Group health analysis
- Activity pattern detection
- Participation balance calculation
- Productivity scoring
- Personalized recommendations
- Nudge generation

**API Calls Needed:**

```dart
// Example: Generate AI insight
POST https://generativelanguage.googleapis.com/v1beta/models/gemini-1.5-flash:generateContent

// Payload example:
{
  "contents": [{
    "parts": [{
      "text": "Analyze this student's activity: completed 8/20 tasks, last active 5 days ago, participation score: 40%. Generate a helpful, encouraging insight."
    }]
  }]
}
```

---

### 4. 📧 Email Service (Optional - For Notifications)

**Options:**

- SendGrid (Free tier: 100 emails/day)
- Firebase Cloud Messaging (Free push notifications)

**Where Used:**

- Task deadline reminders
- Meetup reminders
- AI nudge notifications
- Group activity alerts

**Recommendation:** Start with Firebase Cloud Messaging (FCM) - it's free and integrated with Firebase.

---

## 📊 Total API Cost Estimate

### Development Phase (Testing):

- Firebase: **$0** (free tier)
- Google Maps: **$0** (free credit covers it)
- Gemini Flash: **$0** (free tier)
- **Total: $0/month**

### Production Phase (1,000 active users):

- Firebase: **$0-25/month** (likely free tier)
- Google Maps: **$0-50/month** (free credit + overflow)
- Gemini Flash: **$0** (free tier covers it)
- **Total: $0-75/month**

---

## 🔧 What Needs to Be Done

### ✅ Already Complete

- All UI screens (100%)
- Navigation system
- State management structure
- Data models
- Design system
- User flows

### ⏳ Needs Implementation (Backend Integration)

#### 1. Firebase Integration (2-3 hours)

- [ ] Create Firebase project
- [ ] Add google-services.json (Android)
- [ ] Add GoogleService-Info.plist (iOS)
- [ ] Create firebase_options.dart
- [ ] Implement Firestore queries:
  - User CRUD operations
  - Groups CRUD operations
  - Tasks CRUD operations
  - Meetups CRUD operations
- [ ] Implement real-time listeners
- [ ] Setup file upload to Storage
- [ ] Add authentication flows

**Files to modify:**

- `lib/features/auth/providers/auth_provider.dart`
- `lib/features/groups/providers/groups_provider.dart`
- `lib/features/tasks/providers/tasks_provider.dart`
- `lib/features/meetups/providers/meetups_provider.dart`

#### 2. Gemini AI Integration (3-4 hours)

- [ ] Add Gemini API package
- [ ] Create AI service class
- [ ] Implement insight generation
- [ ] Implement health analysis
- [ ] Implement productivity scoring
- [ ] Create prompt templates

**New files to create:**

- `lib/core/services/gemini_service.dart`
- `lib/core/services/ai_analytics_service.dart`

#### 3. Google Maps Integration (1-2 hours)

- [ ] Add API keys to Android/iOS
- [ ] Implement map view in Meet-Ups
- [ ] Add location picker
- [ ] Implement directions

**Files to modify:**

- `lib/features/meetups/screens/meetups_screen.dart`
- `lib/features/workspace/widgets/meetups_tab.dart`

#### 4. Real-Time Chat (2-3 hours)

- [ ] Setup Firestore chat collection
- [ ] Implement message sending
- [ ] Implement real-time updates
- [ ] Add typing indicators

**Files to modify:**

- `lib/features/workspace/widgets/chat_tab.dart`

#### 5. Push Notifications (1-2 hours)

- [ ] Setup Firebase Cloud Messaging
- [ ] Handle notification permissions
- [ ] Create notification service
- [ ] Implement background handlers

**New files:**

- `lib/core/services/notification_service.dart`

---

## 🚀 Quick Start Integration Order

**Priority 1: Firebase (Required for app to work)**

1. Create Firebase project
2. Add config files
3. Connect authentication
4. Connect Firestore

**Priority 2: Gemini AI (Your differentiator)**

1. Get Gemini API key
2. Create AI service
3. Connect to AI providers
4. Test insight generation

**Priority 3: Google Maps (For meetups)**

1. Get Maps API key
2. Add to Android/iOS
3. Implement map view
4. Test location features

**Priority 4: Polish (Optional)**

1. Push notifications
2. Real-time chat
3. File uploads
4. Analytics

---

## 📝 API Keys You Need to Get

### Immediate (Get These Now):

1. **Firebase**

   - URL: https://console.firebase.google.com
   - What: Project configuration (not API key)
   - Files: google-services.json, GoogleService-Info.plist

2. **Gemini Flash API Key**

   - URL: https://aistudio.google.com/apikey
   - What: API key for AI features
   - Where: Add to environment variables

3. **Google Maps API Key**
   - URL: https://console.cloud.google.com
   - What: API key for maps
   - Where: AndroidManifest.xml, AppDelegate.swift

### Optional (Can add later):

4. **SendGrid API Key** (if you want email notifications)
   - URL: https://app.sendgrid.com
   - Alternative: Use Firebase Cloud Messaging (free)

---

## 💾 Environment Variables Setup

Create `.env` file (add to .gitignore):

```env
# Gemini AI
GEMINI_API_KEY=your_gemini_api_key_here

# Google Maps
GOOGLE_MAPS_API_KEY=your_maps_api_key_here

# SendGrid (optional)
SENDGRID_API_KEY=your_sendgrid_key_here
```

---

## 🔒 Security Notes

1. **Never commit API keys** to Git
2. Use environment variables
3. Restrict API keys in Google Cloud Console
4. Use Firebase Security Rules
5. Implement rate limiting

---

## 📞 Summary

**Get these 3 API keys:**

1. ✅ Firebase project (free) - https://console.firebase.google.com
2. ✅ Gemini Flash API key (free) - https://aistudio.google.com/apikey
3. ✅ Google Maps API key (free $200 credit) - https://console.cloud.google.com

**Estimated setup time:** 1-2 hours for all APIs

**Once you get the keys, I can help you:**

1. Configure Firebase in the app
2. Create Gemini AI service integration
3. Setup Google Maps
4. Connect everything to the existing UI

**Ready when you are!** 🚀
