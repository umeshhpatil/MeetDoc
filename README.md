# MeetDoc

Slot booking between medical representatives (MRs) and doctors. Pilot: Kothrud, Pune.
The full plan is in [MeetDoc-MVP.md](MeetDoc-MVP.md).

## What's here

| Folder | What | Status |
|---|---|---|
| `app/` | MR app (Flutter, Android) | v0.1 early access: works on built-in demo data |
| `backend/` | Laravel 13 API (MySQL 8, Sanctum, MSG91) | week 1 done: schema, OTP login, MR / doctor / assistant profiles |

## MR app v0.1 (early access)

Runs entirely on the phone with demo doctors in Kothrud; nothing is sent to a server.
Data resets when the app is closed. A pretend doctor answers each request after a few
seconds (Dr. Aparna Bhide always suggests another time, so that flow can be tried).

- Login with phone + OTP (any 6 digits in this build), consent checkbox
- Profile setup: name, company, territory, employee code
- Today's plan with reminders and Google Maps directions
- Search doctors by name, specialty, clinic or area
- Doctor detail: MR days, open / taken slots, blocked days, daily limit
- Confirm and send request; cancel; accept or reject a suggested time
- Mark visit completed or not held, with a private note
- English, Hindi and Marathi

### Build

Needs Flutter (stable) and the Android SDK.

```bash
cd app
flutter pub get
flutter test
flutter build apk --release
```

Release builds are signed with the upload key named in `app/android/key.properties`
(not in git). Without that file, release builds use the debug key.

## Backend (week 1)

Laravel 13 on PHP 8.3 and MySQL 8. All times are IST.

Done:
- Full schema from the spec, including the double-booking guard in MySQL
- Phone OTP login: hashed 6-digit codes, 5-minute expiry, single use, 5 tries per code,
  send limits of 1/min and 5/hour per phone and 20/hour per IP; consent recorded at sign-up
- Sanctum tokens for the app; logout; blocked accounts lose access
- MR profile, doctor profile (with Google Maps directions link), assistants (invite by SMS,
  remove, one assistant can work for several doctors), push token saving
- 8 demo doctors in Kothrud (`php artisan db:seed`), the same as the app's demo data

API (all under `/api`): `POST auth/otp/send`, `POST auth/otp/verify`, `POST auth/logout`,
`GET|PATCH me`, `POST devices`, `PUT mr/profile`, `GET|PUT doctor/profile`,
`GET|POST doctor/assistants`, `DELETE doctor/assistants/{id}`.

### Run locally

```bash
cd backend
composer install
cp .env.example .env        # then set DB_PASSWORD
php artisan key:generate
php artisan migrate --seed
php artisan serve
```

With `SMS_DRIVER=log`, OTP codes are written to `storage/logs/laravel.log` instead of being sent.
Tests use the MySQL database `meetdoc_test`: `php artisan test`.
