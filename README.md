# ThinkHub - Student Collaboration Platform

A comprehensive Flutter application for student collaboration with AI-powered accountability features.

## Features

### 🏠 Home (Mission Control)

- Smart greeting with personalized insights
- Active groups snapshot with progress indicators
- Today's agenda (tasks due + meetups)
- AI nudges and suggestions

### 👥 Groups

- **My Groups**: View and manage your active groups
- **Discover Groups**: Find and join new study groups
- Role-based access (Leader/Member)
- Group health monitoring

### 📋 Group Workspace (6 Tabs)

1. **Overview**: Group progress, objectives, members
2. **Tasks**: Kanban-style task board (To Do, In Progress, Done)
3. **Resources**: File uploads, links, notes
4. **Chat**: Structured messaging
5. **Meet-Ups**: Schedule and view group meetups
6. **AI Monitor**: Group health reports and insights

### 📍 Meet-Ups

- Schedule physical meetups
- Location with safety indicators
- Calendar integration
- RSVP and attendance tracking

### 🤖 AI Insights

- Weekly productivity score
- Collaboration metrics
- Personal strengths and areas to improve
- AI-generated insights and nudges

### 👤 Profile

- Personal information
- University and course management
- Collaboration preferences
- AI privacy controls

## AI Features

The AI system provides:

- **Soft Accountability**: Gentle nudges, not punishment
- **Group Health Monitoring**: Activity level and participation balance
- **Personal Insights**: Productivity tracking and improvement suggestions
- **Smart Notifications**: Context-aware reminders

## Design System

### Colors

- **Primary**: Deep Indigo (#3949AB) - Trust, focus
- **Accent**: Green (#4CAF50) - Progress
- **Warning**: Amber (#FFA726) - Not red
- **AI**: Purple (#7E57C2) - AI features

### Typography

- Clean, readable Inter font
- No decorative fonts
- Clear hierarchy

## Tech Stack

- **Framework**: Flutter 3.0+
- **State Management**: Provider
- **Navigation**: go_router
- **Backend**: Firebase (Auth, Firestore, Storage)
- **Maps**: Google Maps Flutter
- **UI Components**: Material Design 3

## Getting Started

### Prerequisites

- Flutter SDK 3.0 or higher
- Dart 3.0 or higher
- Android Studio / VS Code
- Firebase account

### Installation

1. Clone the repository

```bash
git clone <repository-url>
cd thinkhub
```

2. Install dependencies

```bash
flutter pub get
```

3. Configure Firebase

- Create a new Firebase project
- Add Android/iOS apps to Firebase
- Download and add configuration files:
  - `google-services.json` for Android
  - `GoogleService-Info.plist` for iOS

4. Run the app

```bash
flutter run
```

## Project Structure

```
lib/
├── core/
│   ├── models/          # Data models
│   ├── router/          # Navigation
│   ├── theme/           # Design system
│   └── widgets/         # Shared widgets
├── features/
│   ├── ai/             # AI insights
│   ├── auth/           # Authentication
│   ├── groups/         # Groups management
│   ├── home/           # Home screen
│   ├── meetups/        # Meetups
│   ├── onboarding/     # Onboarding flow
│   ├── profile/        # User profile
│   ├── tasks/          # Task management
│   └── workspace/      # Group workspace
└── main.dart
```

## Key Concepts

### Group-First Design

Users don't browse the app—they work in groups. Every feature supports group collaboration.

### Action > Chat

Tasks, meetings, and progress come first. Chat is secondary.

### Soft Accountability

AI provides insights and suggestions without judgment or punishment.

### Visibility

Make collaboration visible: who's doing what, who's stuck, who needs help.

## Development Roadmap

### MVP (Current)

- ✅ Core navigation
- ✅ Authentication
- ✅ Groups management
- ✅ Task board
- ✅ Meetups scheduling
- ✅ AI insights dashboard
- ✅ Profile management

### Future Features

- [ ] Real-time chat
- [ ] File version control
- [ ] Advanced AI recommendations
- [ ] Video meetups
- [ ] Calendar sync
- [ ] Push notifications
- [ ] Analytics dashboard
- [ ] Export reports

## Contributing

1. Fork the repository
2. Create a feature branch
3. Commit your changes
4. Push to the branch
5. Open a Pull Request

## License

This project is proprietary software. All rights reserved.

## Contact

For questions or support, contact the development team.

---

Built with ❤️ for students who want to collaborate smarter.
