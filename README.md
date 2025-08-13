# 🎯 Scumpoke - Planning Poker for the Scum

A fun and humorous planning poker app built with Flutter and Firebase, where "Poke Masters" manage voting tables and "Scum" (team members) vote on story points in real-time.

## ✨ Features

- **Real-time Voting**: Live updates using Firebase Firestore
- **Role-based Access**: Poke Masters can create/manage rooms, Scum can vote
- **Fun Design**: Dark theme with neon accents and humorous UI elements
- **Cross-platform**: Works on iOS, Android, and Web
- **Anonymous Authentication**: Quick access without account creation
- **Planning Poker Cards**: Standard Fibonacci sequence (0, 1, 2, 3, 5, 8, 13, 21) plus special cards (?, ∞, ☕)

## 🚀 Getting Started

### Prerequisites

- Flutter SDK (3.10.0 or higher)
- Dart SDK
- Firebase project
- Android Studio / VS Code with Flutter extensions

### Installation

1. **Clone the repository**
   ```bash
   git clone <repository-url>
   cd scumpoke
   ```

2. **Install dependencies**
   ```bash
   flutter pub get
   ```

3. **Firebase Setup**
   
   a. Create a new Firebase project at [Firebase Console](https://console.firebase.google.com/)
   
   b. Enable the following services:
      - Authentication (Anonymous)
      - Firestore Database
   
   c. Update `lib/firebase_options.dart` with your Firebase configuration:
      ```dart
      static const FirebaseOptions web = FirebaseOptions(
        apiKey: 'your-actual-api-key',
        appId: 'your-actual-app-id',
        messagingSenderId: 'your-actual-sender-id',
        projectId: 'your-actual-project-id',
        authDomain: 'your-actual-project-id.firebaseapp.com',
        storageBucket: 'your-actual-project-id.appspot.com',
      );
      ```
   
   d. For Android: Add `google-services.json` to `android/app/`
   e. For iOS: Add `GoogleService-Info.plist` to `ios/Runner/`

4. **Run the app**
   ```bash
   # For web
   flutter run -d chrome
   
   # For Android
   flutter run -d android
   
   # For iOS
   flutter run -d ios
   ```

## 🎮 How to Use

### For Poke Masters

1. **Login**: Enter your name and select "Poke Master" role
2. **Create Room**: Click "Create New Room" and enter room name
3. **Manage Voting**: 
   - Reset room to start new voting rounds
   - Reveal cards when all votes are in
   - Monitor participant activity

### For Scum (Team Members)

1. **Login**: Enter your name and select "Scum" role
2. **Join Room**: Use room code provided by Poke Master
3. **Vote**: Select planning poker card value
4. **View Results**: See all votes when cards are revealed

## 🏗️ Project Structure

```
scumpoke/
├── lib/
│   ├── app/
│   │   ├── app.dart              # Main app configuration
│   │   └── theme/
│   │       └── app_theme.dart    # App theme and styling
│   ├── features/
│   │   ├── auth/                 # Authentication feature
│   │   ├── room/                 # Room management feature
│   │   └── voting/               # Voting feature
│   ├── shared/
│   │   ├── models/               # Data models
│   │   ├── services/             # Firebase services
│   │   └── widgets/              # Reusable widgets
│   └── main.dart                 # App entry point
├── assets/                        # Images, fonts, etc.
└── pubspec.yaml                  # Dependencies
```

## 🔧 Configuration

### Firebase Rules

Set up Firestore security rules:

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    // Users can read/write their own data
    match /users/{userId} {
      allow read, write: if request.auth != null && request.auth.uid == userId;
    }
    
    // Room access
    match /rooms/{roomId} {
      allow read, write: if request.auth != null;
    }
    
    // Vote access
    match /votes/{roomId}/userVotes/{userId} {
      allow read, write: if request.auth != null;
    }
  }
}
```

### Environment Variables

Create a `.env` file for sensitive configuration:
```env
FIREBASE_API_KEY=your_api_key
FIREBASE_PROJECT_ID=your_project_id
```

## 🎨 Customization

### Theme Colors

Modify `lib/app/theme/app_theme.dart` to change the app's appearance:

```dart
static const Color primaryColor = Color(0xFF00FF88);    // Neon green
static const Color secondaryColor = Color(0xFFFF6B9D);  // Neon pink
static const Color accentColor = Color(0xFF00D4FF);     // Neon blue
```

### Planning Poker Cards

Customize card values in `lib/shared/models/vote.dart`:

```dart
static const List<String> values = [
  '0', '1', '2', '3', '5', '8', '13', '21', '?', '∞', '☕'
];
```

## 🚀 Deployment

### Web Deployment

```bash
flutter build web
# Deploy the build/web folder to your hosting service
```

### Android Release

```bash
flutter build apk --release
# Or for app bundle: flutter build appbundle --release
```

### iOS Release

```bash
flutter build ios --release
# Archive and distribute through Xcode
```

## 🤝 Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Add tests if applicable
5. Submit a pull request

## 📝 License

This project is licensed under the MIT License - see the LICENSE file for details.

## 🙏 Acknowledgments

- Flutter team for the amazing framework
- Firebase for real-time backend services
- The planning poker community for the concept

## 🆘 Support

If you encounter any issues:

1. Check the Firebase console for errors
2. Verify your Firebase configuration
3. Check Flutter doctor: `flutter doctor`
4. Open an issue on GitHub

---

**Happy Planning Poker! 🎯☕**
