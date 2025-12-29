# Setup Guide - One-Minute Reflection Alarm

This guide will help you set up the complete application from scratch.

## Prerequisites

- Node.js (v16 or higher)
- Flutter SDK (v3.0 or higher)
- MongoDB Atlas account (free tier works)
- Google Cloud Console account (for OAuth)
- AWS account (for S3 storage, optional - can use local storage for development)

## Step 1: Backend Setup

### 1.1 Install Backend Dependencies

```bash
cd backend
npm install
```

### 1.2 Configure MongoDB Atlas

1. Go to [MongoDB Atlas](https://www.mongodb.com/cloud/atlas)
2. Create a free cluster
3. Create a database user
4. Whitelist your IP address (or use 0.0.0.0/0 for development)
5. Get your connection string

### 1.3 Configure Google OAuth

1. Go to [Google Cloud Console](https://console.cloud.google.com/)
2. Create a new project or select existing
3. Enable Google+ API
4. Go to "Credentials" → "Create Credentials" → "OAuth 2.0 Client ID"
5. Choose "Web application"
6. Add authorized redirect URIs (for development: `http://localhost:3000`)
7. Copy the Client ID

### 1.4 Configure AWS S3 (Optional for Development)

For development, you can skip this and modify the upload route to save files locally.

1. Create an S3 bucket
2. Create an IAM user with S3 access
3. Get Access Key ID and Secret Access Key

### 1.5 Create Backend Environment File

```bash
cd backend
cp .env.example .env
```

Edit `.env` with your values:

```env
PORT=3000
NODE_ENV=development

MONGODB_URI=mongodb+srv://username:password@cluster.mongodb.net/reflection_alarm?retryWrites=true&w=majority

JWT_SECRET=your-super-secret-jwt-key-change-this-in-production

GOOGLE_CLIENT_ID=your-google-client-id.apps.googleusercontent.com

AWS_ACCESS_KEY_ID=your-aws-access-key
AWS_SECRET_ACCESS_KEY=your-aws-secret-key
AWS_REGION=us-east-1
AWS_S3_BUCKET=reflection-alarm-audio
```

### 1.6 Start Backend Server

```bash
npm run dev
```

The server should start on `http://localhost:3000`

## Step 2: Flutter App Setup

### 2.1 Install Flutter Dependencies

```bash
cd flutter_app
flutter pub get
```

### 2.2 Generate Hive Adapters

```bash
flutter pub run build_runner build --delete-conflicting-outputs
```

### 2.3 Configure API Base URL

Edit `flutter_app/lib/services/api_service.dart`:

```dart
static const String baseUrl = 'http://YOUR_BACKEND_URL/api';
```

For Android emulator, use `http://10.0.2.2:3000/api`
For physical device, use your computer's local IP (e.g., `http://192.168.1.100:3000/api`)

### 2.4 Configure Google Sign-In (Android)

1. In Google Cloud Console, create an Android OAuth client
2. Add your package name: `com.reflectionalarm.app`
3. Get the SHA-1 fingerprint:
   ```bash
   cd android
   ./gradlew signingReport
   ```
4. Add the SHA-1 to your Android OAuth client
5. Download `google-services.json` and place it in `android/app/`

### 2.5 Run Flutter App

```bash
flutter run
```

## Step 3: Testing

### Test Backend

1. Health check: `curl http://localhost:3000/health`
2. Should return: `{"status":"ok","timestamp":"..."}`

### Test Flutter App

1. Launch the app
2. Sign in with Google
3. Create a reflection
4. Check history
5. View insights

## Troubleshooting

### Backend Issues

**MongoDB Connection Error:**
- Check your connection string
- Verify IP whitelist includes your IP
- Check database user credentials

**Google OAuth Error:**
- Verify Client ID is correct
- Check redirect URIs match
- Ensure Google+ API is enabled

**JWT Errors:**
- Make sure JWT_SECRET is set
- Check token expiration (30 days default)

### Flutter Issues

**Build Errors:**
- Run `flutter clean`
- Run `flutter pub get`
- Run `flutter pub run build_runner build --delete-conflicting-outputs`

**API Connection Errors:**
- Check backend is running
- Verify API base URL is correct
- For Android emulator, use `10.0.2.2` instead of `localhost`
- Check network permissions in AndroidManifest.xml

**Google Sign-In Errors:**
- Verify SHA-1 fingerprint is added to Google Cloud Console
- Check `google-services.json` is in correct location
- Ensure package name matches

**Hive Errors:**
- Run `flutter pub run build_runner build --delete-conflicting-outputs`
- Check that `reflection_model.g.dart` exists

## Development Tips

1. **Offline Testing:** Disable WiFi to test offline functionality
2. **Sync Testing:** Create reflections offline, then enable WiFi and sync
3. **Notifications:** Test on a physical device for best results
4. **Voice Recording:** Requires microphone permission on device

## Production Deployment

### Backend

1. Use environment variables for all secrets
2. Set `NODE_ENV=production`
3. Use a process manager like PM2
4. Set up SSL/HTTPS
5. Configure CORS properly

### Flutter

1. Update API base URL to production backend
2. Build release APK: `flutter build apk --release`
3. Or build app bundle: `flutter build appbundle`
4. Sign the app with your keystore

## Next Steps

- [ ] Add iOS configuration
- [ ] Implement PDF export
- [ ] Add audio playback
- [ ] Enhance insights with charts
- [ ] Add more prompt personalization
- [ ] Implement Pro features


