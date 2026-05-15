# One-Minute Reflection Alarm

A daily reflection app that lets users reflect on life in one minute, store entries in MongoDB, and get insightful trends over time.


## Features

- **Daily Reflection Prompts**: Personalized prompts based on past responses
- **60-Second Timer**: Quick, focused reflection sessions
- **Text + Voice Input**: Write or record your reflections
- **MongoDB Backend**: Cloud storage with offline-first architecture
- **Weekly Insights**: Trends, themes, and statistics
- **Daily Notifications**: Reminders to reflect
- **Offline Support**: Works offline, syncs when online

## Project Structure

```
.
├── backend/          # Node.js/Express API
│   ├── models/       # MongoDB models
│   ├── routes/       # API routes
│   ├── middleware/   # Auth middleware
│   └── data/         # Prompts data
│
└── flutter_app/      # Flutter mobile app
    ├── lib/
    │   ├── models/       # Data models
    │   ├── providers/    # State management
    │   ├── screens/      # UI screens
    │   └── services/     # API, storage, notifications
    └── assets/           # Prompts and resources
```

## Setup Instructions

### Backend Setup

1. Navigate to backend directory:
```bash
cd backend
```

2. Install dependencies:
```bash
npm install
```

3. Configure environment variables:
```bash
cp .env.example .env
# Edit .env with your credentials
```

4. Start the server:
```bash
npm run dev
```

### Flutter App Setup

1. Navigate to Flutter app directory:
```bash
cd flutter_app
```

2. Install dependencies:
```bash
flutter pub get
```

3. Generate Hive adapters:
```bash
flutter pub run build_runner build
```

4. Update API base URL in `lib/services/api_service.dart`

5. Run the app:
```bash
flutter run
```

## Configuration

### MongoDB Atlas
- Create a cluster on MongoDB Atlas
- Get connection string
- Add to `backend/.env` as `MONGODB_URI`

### Google OAuth
- Create OAuth 2.0 credentials in Google Cloud Console
- Add Client ID to `backend/.env` as `GOOGLE_CLIENT_ID`
- Configure in Flutter app for Google Sign-In

### AWS S3 (Audio Storage)
- Create S3 bucket
- Add credentials to `backend/.env`
- Configure bucket permissions

## API Endpoints

- `POST /api/auth/google` - Google Sign-In
- `GET /api/reflections` - List reflections
- `POST /api/reflections` - Create reflection
- `POST /api/reflections/sync` - Sync offline reflections
- `GET /api/insights/weekly` - Weekly insights
- `POST /api/upload/audio` - Upload audio file

## Tech Stack

**Backend:**
- Node.js + Express
- MongoDB Atlas
- JWT authentication
- AWS S3 for audio storage

**Mobile:**
- Flutter
- Provider for state management
- Hive for offline storage
- Google Sign-In
- Local notifications

## Privacy & Security

- No analytics on reflection content
- Audio files encrypted in transit and at rest
- Local cache encrypted
- Clear disclaimer: Not therapy, just reflection

## License

MIT


