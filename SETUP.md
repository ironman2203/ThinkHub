# ThinkHub - Quick Setup Guide

## 🚀 Getting Started

### 1. Install Flutter

Make sure you have Flutter 3.0+ installed:

```bash
flutter --version
```

If not installed, visit: https://flutter.dev/docs/get-started/install

### 2. Install Dependencies

```bash
cd StudentHub
flutter pub get
```

### 3. Firebase Setup

#### Create Firebase Project

1. Go to https://console.firebase.google.com
2. Create a new project called "ThinkHub"
3. Enable Email/Password authentication
4. Create a Firestore database
5. Enable Firebase Storage

#### Android Configuration

1. Add Android app to Firebase
   - Package name: `com.thinkhub.app` (or your choice)
2. Download `google-services.json`
3. Place it in `android/app/`

#### iOS Configuration

1. Add iOS app to Firebase
   - Bundle ID: `com.thinkhub.app` (or your choice)
2. Download `GoogleService-Info.plist`
3. Place it in `ios/Runner/`

### 4. Firebase Options File

Create `lib/firebase_options.dart`:

```dart
import 'package:firebase_core/firebase_core.dart';

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    // Add your Firebase configuration here
    // You can get this from Firebase console
    return const FirebaseOptions(
      apiKey: 'YOUR_API_KEY',
      appId: 'YOUR_APP_ID',
      messagingSenderId: 'YOUR_SENDER_ID',
      projectId: 'YOUR_PROJECT_ID',
    );
  }
}
```

### 5. Update Main.dart

Ensure Firebase initialization uses your options:

```dart
await Firebase.initializeApp(
  options: DefaultFirebaseOptions.currentPlatform,
);
```

### 6. Google Maps Setup (Optional)

#### Android

1. Get a Google Maps API key from Google Cloud Console
2. Add to `android/app/src/main/AndroidManifest.xml`:

```xml
<meta-data
    android:name="com.google.android.geo.API_KEY"
    android:value="YOUR_MAPS_API_KEY"/>
```

#### iOS

1. Add to `ios/Runner/AppDelegate.swift`:

```swift
GMSServices.provideAPIKey("YOUR_MAPS_API_KEY")
```

### 7. Run the App

#### Debug Mode

```bash
flutter run
```

#### Release Mode (Android)

```bash
flutter build apk --release
```

#### Release Mode (iOS)

```bash
flutter build ios --release
```

## 📱 Test Accounts

For development, you can use these test credentials:

- Email: test@university.edu
- Password: test123

Or create a new account through the signup flow.

## 🔧 Common Issues

### 1. Gradle Build Failed

```bash
cd android
./gradlew clean
cd ..
flutter clean
flutter pub get
flutter run
```

### 2. CocoaPods Issues (iOS)

```bash
cd ios
pod deintegrate
pod install
cd ..
flutter run
```

### 3. Firebase Not Initialized

Make sure you've added the configuration files and initialized Firebase in main.dart

### 4. Missing Packages

```bash
flutter pub get
flutter pub upgrade
```

## 📂 Project Structure

```
lib/
├── core/               # Core functionality
│   ├── models/        # Data models (User, Group, Task, etc.)
│   ├── router/        # Navigation setup
│   ├── theme/         # Colors, typography, theme
│   └── widgets/       # Shared widgets
├── features/          # Feature modules
│   ├── ai/           # AI insights
│   ├── auth/         # Authentication
│   ├── groups/       # Groups management
│   ├── home/         # Home screen
│   ├── meetups/      # Meetups
│   ├── onboarding/   # Welcome, signup, login
│   ├── profile/      # User profile
│   ├── tasks/        # Task management
│   └── workspace/    # Group workspace tabs
└── main.dart         # App entry point
```

## 🎨 Key Features Implemented

✅ **Onboarding Flow**

- Welcome screen
- Sign up / Login
- University verification
- Interests selection

✅ **Home (Mission Control)**

- Smart greeting with AI
- Active groups carousel
- Today's agenda
- AI nudges

✅ **Groups**

- My Groups tab
- Discover Groups tab
- Group cards with health indicators

✅ **Group Workspace (6 Tabs)**

- Overview (progress, members)
- Tasks (Kanban board)
- Resources (files, links)
- Chat (messaging)
- Meet-Ups (scheduling)
- AI Monitor (health reports)

✅ **Meet-Ups**

- Schedule meetups
- Location with safety tags
- Calendar integration ready

✅ **AI Insights**

- Productivity score
- Weekly trends
- Strengths & improvements
- Personal insights

✅ **Profile**

- User information
- Course management
- AI privacy controls
- Settings

## 🚧 Next Steps

1. **Connect Firebase**

   - Implement actual Firestore queries
   - Setup real-time listeners
   - Add authentication flows

2. **Implement Real-Time Features**

   - Chat messaging
   - Live updates
   - Push notifications

3. **Add Maps Integration**

   - Display meetup locations
   - Nearby study spots
   - Directions

4. **AI Backend**

   - Setup AI service
   - Implement analytics
   - Generate insights

5. **Testing**
   - Unit tests
   - Widget tests
   - Integration tests

## 💡 Tips

- Use dummy data in providers for now (already set up)
- Each provider has getDummy\* methods for testing
- Firebase integration is ready, just needs config
- All UI is complete and functional

## 📞 Support

If you encounter issues:

1. Check Flutter doctor: `flutter doctor -v`
2. Clean build: `flutter clean && flutter pub get`
3. Check Firebase console for errors
4. Verify all packages are compatible

Happy coding! 🎉
