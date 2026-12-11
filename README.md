# MeetDoc

Slot booking between medical representatives (MRs) and doctors. Pilot: Kothrud, Pune.
The full plan is in [MeetDoc-MVP.md](MeetDoc-MVP.md).

## What's here

| Folder | What | Status |
|---|---|---|
| `app/` | MR app (Flutter, Android) | v0.1 early access: works on built-in demo data |
| backend | Laravel API + doctor web | not started |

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
