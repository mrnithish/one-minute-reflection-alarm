# Reflection Alarm Backend API

Node.js/Express backend for the One-Minute Reflection Alarm app.

## Setup

1. Install dependencies:
```bash
npm install
```

2. Copy `.env.example` to `.env` and fill in your credentials:
```bash
cp .env.example .env
```

3. Configure:
   - MongoDB Atlas connection string
   - Google OAuth Client ID
   - AWS S3 credentials (for audio storage)
   - JWT secret

4. Start the server:
```bash
npm run dev  # Development with nodemon
# or
npm start    # Production
```

## API Endpoints

### Authentication
- `POST /api/auth/google` - Google Sign-In
- `GET /api/auth/me` - Get current user

### Reflections
- `POST /api/reflections` - Create reflection
- `GET /api/reflections` - List user reflections (paginated)
- `GET /api/reflections/:id` - Get single reflection
- `POST /api/reflections/sync` - Sync offline reflections
- `GET /api/reflections/recent/prompts` - Get recent prompts (for personalization)
- `DELETE /api/reflections/:id` - Delete reflection

### Insights
- `GET /api/insights/weekly` - Weekly insights
- `GET /api/insights/monthly` - Monthly summary

### Upload
- `POST /api/upload/audio` - Upload audio file
- `GET /api/upload/audio/:key` - Get signed URL for audio playback

## Authentication

All endpoints except `/api/auth/*` require a Bearer token in the Authorization header:
```
Authorization: Bearer <JWT_TOKEN>
```

## Database Schema

See `models/User.js` and `models/Reflection.js` for schema definitions.


