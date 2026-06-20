# SkillTok — AI-Powered Short-Form Learning Platform

A TikTok-style educational video platform where courses are broken into short, AI-split lessons. Users scroll vertically like TikTok while the system intelligently adapts content based on behavior.

## Tech Stack

**Backend:** Django 5+, DRF, Celery, Redis, Cloudinary, SQLite/PostgreSQL
**Mobile:** Flutter, Riverpod, Clean Architecture, Chewie + video_player

## Backend Setup

```bash
cd backend
python -m venv venv
source venv/bin/activate
pip install -r requirements.txt
cp .env.example .env
python manage.py migrate
python manage.py seed_data
python manage.py runserver
```

### Celery (for AI video processing)

```bash
celery -A config worker -l info
```

## Flutter Setup

```bash
cd mobile
flutter pub get
flutter run
```

## API Endpoints

| Endpoint | Description |
|---|---|
| `POST /api/auth/register/` | Register |
| `POST /api/auth/login/` | Login |
| `GET /api/auth/me/` | Current user |
| `GET /api/feed/` | Personalized feed |
| `GET /api/courses/` | List courses |
| `GET /api/courses/{id}/` | Course detail with modules |
| `GET /api/lessons/{id}/` | Lesson detail |
| `POST /api/track/watch/` | Track watch event |
| `POST /api/creator/upload/` | Upload video |
| `GET /api/creator/dashboard/` | Creator dashboard |
| `GET /api/creator/analytics/` | Creator analytics |
| `GET /api/docs/` | Swagger docs |

## Demo Credentials

- Instructor: `instructor@skilltok.io` / `password123`
- Student: `student@skilltok.io` / `password123`

## Database

SQLite for development. Production-ready for PostgreSQL — UUID PKs, proper indexing, no SQLite hacks.
