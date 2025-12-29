# Reflection Alarm Flutter App

Flutter mobile app for the One-Minute Reflection Alarm.

## Setup

1. Install Flutter dependencies:
```bash
flutter pub get
```

2. Generate Hive adapters:
```bash
flutter pub run build_runner build
```

3. Configure API base URL in `lib/services/api_service.dart`:
```dart
static const String baseUrl = 'YOUR_BACKEND_URL/api';
```

4. Configure Google Sign-In:
   - Add your Google OAuth Client ID to `android/app/build.gradle`
   - Configure iOS if needed

5. Run the app:
```bash
flutter run
```

## Features

- ✅ Google Sign-In authentication
- ✅ Daily reflection prompts with personalization
- ✅ 60-second timer for reflections
- ✅ Text and voice input
- ✅ Offline storage with sync
- ✅ History view
- ✅ Weekly insights
- ✅ Daily notifications
- ✅ Settings and export

## Project Structure

- `lib/models/` - Data models
- `lib/providers/` - State management (Provider)
- `lib/screens/` - UI screens
- `lib/services/` - API, storage, notifications
- `assets/` - Prompts and images


