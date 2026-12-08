# EduRide: Parent App

EduRide is a school transport app for parents. Parents register their children, find a trusted driver, book trips and follow the driver live on a map.

This repository has two parts:

| Folder | What it is | Stack |
|---|---|---|
| `/` (root) | Mobile app for parents | Flutter, Dio, Google Maps |
| `backend/` | REST API | NestJS, PostgreSQL (TypeORM), JWT, Google Maps APIs |

## Features

- **Accounts:** register and log in with JWT; the session is remembered on the phone.
- **Children:** add, edit and remove children (name, age, school, grade).
- **Drivers:** search by name or car, city and time of day, with ratings, reviews and working hours.
- **Bookings:** choose a child, pickup address, school, date and time. The API validates the driver's hours and rejects past dates.
- **Live tracking:** a Google Map shows the driver and pickup markers, with distance and ETA refreshed every 5 seconds, and a "Call Driver" button.
- **Notifications:** booking sent, booking confirmed, driver arriving and booking cancelled.
- **Google Maps on the server:** addresses are geocoded and the ETA comes from the Distance Matrix API, with an offline estimate when no key is set.

## Architecture

```
Flutter app ──HTTP/JSON + JWT──▶ NestJS API ──TypeORM──▶ PostgreSQL
                                      │
                                      └──▶ Google Geocoding / Distance Matrix
```

**Backend modules:** `auth`, `users`, `children`, `drivers` (+ reviews), `bookings` (+ tracking and the driver simulator), `notifications`, `maps`.

**App structure:** feature folders (`lib/features/<feature>/data` for models and repositories, `presentation` for screens) on top of a shared `core/` (API client, session storage, widgets).

## Quick start

### 1. Database and API

You need Node.js 20+ and PostgreSQL 14+, or just Docker.

```bash
cd backend
cp .env.example .env          # then edit JWT_SECRET (and GOOGLE_MAPS_API_KEY if you have one)
npm install

# Option A: Postgres with Docker
docker compose up -d db

# Option B: your own Postgres
#   CREATE USER eduride WITH PASSWORD 'eduride' CREATEDB;
#   CREATE DATABASE eduride OWNER eduride;

npm run seed                  # demo data (wipes the tables!)
npm run start:dev             # http://localhost:3000/api
```

- **API docs (Swagger):** http://localhost:3000/api/docs
- **Demo account:** `parent@email.com` / `password123`

### 2. Flutter app

```bash
flutter pub get
flutter run
```

**Where the app looks for the API:**

| Device | URL used | What to do |
|---|---|---|
| Android emulator | `http://10.0.2.2:3000/api` | nothing (default) |
| iOS simulator / desktop / web | `http://localhost:3000/api` | nothing (default) |
| Real phone on the same Wi-Fi | your PC's IP | `flutter run --dart-define=API_URL=http://192.168.1.20:3000/api` |

### 3. Google Maps key (needed to see the maps)

Create a key in Google Cloud Console. Enable **Maps SDK for Android** and **Maps SDK for iOS** for the app, plus **Geocoding API** and **Distance Matrix API** for the backend.

- **Android:** add `MAPS_API_KEY=your_key` to `android/local.properties`. That file is not committed.
- **iOS:** set the `MAPS_API_KEY` value in `ios/Runner/Info.plist`. The iOS map crashes without a key.
- **Backend (optional):** set `GOOGLE_MAPS_API_KEY` in `backend/.env`. Without it, the API uses straight-line distance and city-centre coordinates.

## Driver simulator (for demos)

There is no driver app yet. With `SIMULATE_DRIVERS=true` in `backend/.env`, the backend:

1. accepts each pending booking after about 10 seconds, and sends a "Booking Confirmed" notification;
2. moves the driver of every upcoming confirmed booking towards the pickup point, so the tracking screen shows the car moving;
3. sends a "Driver Arriving" notification when the car is close.

A real driver app would send its GPS position to `PATCH /api/drivers/:id/location` with the `x-driver-key` header.

## API overview

All routes are under `/api`. Routes marked 🔒 need `Authorization: Bearer <token>`.

| Method | Route | Description |
|---|---|---|
| POST | `/auth/register` | Create a parent account and return a token |
| POST | `/auth/login` | Log in and return a token |
| GET / PATCH 🔒 | `/users/me` | Read or update the profile |
| GET / POST 🔒 | `/children` | List or add children |
| PATCH / DELETE 🔒 | `/children/:id` | Update or remove a child |
| GET 🔒 | `/drivers?city=&q=&time=HH:mm` | Search drivers |
| GET 🔒 | `/drivers/:id` | Driver details |
| GET / POST 🔒 | `/drivers/:id/reviews` | Read or add reviews (updates the rating) |
| PATCH | `/drivers/:id/location` | GPS update from the driver app (`x-driver-key`) |
| GET / POST 🔒 | `/bookings` | List or create bookings |
| GET 🔒 | `/bookings/:id` | Booking details |
| PATCH 🔒 | `/bookings/:id/cancel` | Cancel a pending or confirmed booking |
| GET 🔒 | `/bookings/:id/tracking` | Driver position, distance and ETA |
| GET 🔒 | `/notifications` | Latest notifications |
| PATCH 🔒 | `/notifications/read-all` | Mark everything as read |
| GET | `/health` | Health check |

A parent can only see and change their own children and bookings. Another account gets `404`.

## Tests

```bash
# Backend: 17 end-to-end tests against a real PostgreSQL database
createdb -O eduride eduride_test     # once
cd backend && npm run test:e2e

# App: model and widget tests
flutter test
```

## Author

Oussema Zayene. 3rd-year engineering student at ENISo.
