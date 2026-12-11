# MeetDoc MVP: MR and Doctor Slot Booking App

> Starter prompt for Claude Code: "Read MeetDoc-MVP.md. Start with week 1: set up the Laravel backend with MySQL migrations for the schema below, phone OTP auth, and doctor/MR profiles. Ask me before choosing any library I haven't listed; section 15 lists the decisions already made."

## 1. Goal
An MR (medical representative) can request a visit slot with a doctor, and the doctor can approve or decline it. Nothing else. Prove it works for one small area (one locality in Pune) before expanding.

## 2. Users and platforms
| User | Platform | Why |
|---|---|---|
| MR | Flutter app (Android first) | Uses it daily on the road |
| Doctor | Web page (PHP + Alpine.js), no install | Removes the adoption barrier; link shared on WhatsApp |
| Clinic assistant | Same web page, own phone login, linked to one or more doctors | Assistants often manage the doctor's schedule |
| Admin | Simple PHP admin panel | Verify doctors, see usage |

## 3. MVP features

### Doctor side (web)
- Sign up / log in with phone OTP
- Profile: name, specialty, clinic, address, area
- Set MR visiting hours per weekday and slot length (5, 10 or 15 min)
- Max MR visits per day
- See requests, then Approve / Decline / Suggest another time
- Block a day (holiday, conference)
- Option: "Not accepting MR visits"
- Invite a clinic assistant by phone number; the assistant can do everything above except edit the profile or remove assistants

### MR side (Flutter app)
- Sign up with phone OTP, plus company and territory
- Search doctors by name, specialty or area
- See available slots, then request a slot
- My visits: pending, confirmed, counter-proposed, declined; cancel and reschedule
- Accept or reject a time the doctor suggested
- Today's plan: confirmed visits in time order, with a Directions button per clinic
- Directions: tapping it opens Google Maps (app if installed, else browser) with the clinic as destination; the app builds no maps or routing itself (see section 9a)
- After each visit: mark it completed (with an optional private note) or not held (and say why)
- Language setting: English, Hindi or Marathi, chosen on the login screen or later in Profile > Settings. It applies to the app, push notifications and SMS. Doctor names, clinics and addresses stay as entered

### Both
- Push notifications to the MR app (FCM)
- Doctors are notified by SMS with a link to the dashboard (see section 9); browser push is an optional extra, not relied on
- Reminder 1 hour before a confirmed slot

## 4. Out of scope for the MVP
Chemist ordering, payments, chat, samples tracking, company dashboards, analytics, multi-branch hospitals, iOS, automated WhatsApp messages (WhatsApp Business API).

## 5. Core flow
1. Doctor sets "MR hours: Tue/Thu 2-3 pm, 10-min slots".
2. MR searches, picks the doctor, chooses Thursday 2:20 pm.
3. Request goes to the doctor as pending. The slot is held, so no other MR can request it.
4. Doctor (or assistant):
   - approves, and the MR is notified; or
   - declines with an optional reason, and the slot is released; or
   - suggests another time, and the original slot is released. The MR accepts (the visit becomes approved for the new time, if that slot is still free) or rejects (the visit becomes declined).
5. Slot appears in the MR's Today's plan; reminder an hour before.
6. After the slot ends, the MR marks the visit completed or not held.

## 6. Business rules

### Time
- All dates and times are stored and shown in IST (Asia/Kolkata). The app is configured with that timezone; no per-user timezones in the MVP.

### Slot holding and double booking
- A slot is held while an appointment is `pending` or `approved`. `counter_proposed`, `declined`, `cancelled`, `completed` and `no_show` do not hold a slot.
- MySQL has no partial unique indexes, so use a stored generated column:
  `active_slot TINYINT AS (IF(status IN ('pending','approved'), 1, NULL)) STORED`
  with `UNIQUE (doctor_id, slot_date, slot_start, active_slot)`. Rows where `active_slot` is NULL never conflict.
- Pending requests expire if the doctor hasn't answered by the slot's start time; a scheduled job marks them `declined` with reason "No response" and notifies the MR.
- A suggested time is checked when it is proposed and checked again when the MR accepts it; if it is taken by then, the MR is told and the request goes back to the doctor as declined.

### Max MR visits per day
- `max_mr_per_day` counts `approved` (and later `completed`) appointments for that doctor on that date.
- Checked when the doctor approves: approving is refused once the cap is reached, inside a transaction that locks the doctor's row (`SELECT ... FOR UPDATE`) so two approvals can't both get through.
- Checked when slots are listed: if the cap is reached, the date shows no available slots.

### Changing settings after bookings exist
- Changing hours or slot length only affects slots generated afterwards. Existing `pending` and `approved` appointments keep their times.
- Blocking a day that already has `pending` or `approved` appointments shows the doctor how many will be cancelled; confirming cancels them and notifies each MR.
- Turning off "accepting MR visits" stops new requests; existing appointments stay unless the doctor cancels them.

### Completing visits and no-shows
- Only the MR sets the outcome, at or after `slot_start`:
  - `completed`: the visit happened (visit note optional).
  - `no_show` with `no_show_party`: `mr` (I couldn't make it) or `doctor` (doctor unavailable).
- Approved visits still unmarked at the end of the day stay `approved` and count as "outcome unknown" in pilot metrics. The MR app prompts for them the next morning.

### Assistants
- An assistant is a user with role `assistant`, linked to doctors through `doctor_assistants`.
- Every action records who did it (`acted_by_user_id`), so the doctor can see what the assistant approved.

## 7. Database schema (MySQL)
```
users              (id, role[mr|doctor|assistant|admin], name, phone UNIQUE, email,
                    status, locale[en|hi|mr] DEFAULT 'en', consent_at,
                    privacy_policy_version, created_at)
mr_profiles        (user_id, company, territory, employee_code)
doctors            (id, user_id, specialty, clinic_name, address, area, city,
                    lat, lng, slot_minutes, max_mr_per_day, accepts_mr, is_verified)
doctor_assistants  (id, doctor_id, user_id, created_at)   UNIQUE(doctor_id, user_id)
doctor_hours       (id, doctor_id, weekday, start_time, end_time)
doctor_blocks      (id, doctor_id, block_date, reason)    UNIQUE(doctor_id, block_date)
appointments       (id, doctor_id, mr_id, slot_date, slot_start, slot_end,
                    status[pending|approved|counter_proposed|declined|cancelled|completed|no_show],
                    proposed_date, proposed_start, proposed_end,
                    decline_reason, no_show_party[mr|doctor] NULL,
                    acted_by_user_id, reminder_sent_at,
                    active_slot (generated, see 6), created_at, updated_at)
                    UNIQUE(doctor_id, slot_date, slot_start, active_slot)
visit_notes        (id, appointment_id, mr_id, note, created_at)
devices            (id, user_id, platform[android|web], fcm_token, created_at)
otp_codes          (id, phone, code_hash, attempts, expires_at, consumed_at, created_at)
```
Laravel's own `jobs`, `failed_jobs` and `cache` tables are also needed for the queue and rate limiting.

## 8. API endpoints (REST, JSON)
```
POST  /auth/otp/send            POST /auth/otp/verify
GET   /doctors?q=&area=&specialty=
GET   /doctors/{id}/slots?date=
POST  /appointments                    (MR requests)
GET   /appointments?status=&date=      (own list: an MR sees their requests;
                                        a doctor or assistant sees the doctor's)
PATCH /appointments/{id}               action = approve | decline | propose | accept_proposal |
                                        reject_proposal | cancel | reschedule | complete | no_show
GET   /plan/today
POST  /appointments/{id}/note
PUT   /doctor/hours       PUT /doctor/blocks
POST  /doctor/assistants  DELETE /doctor/assistants/{id}
POST  /devices                         (save push token and platform)
PATCH /me                              (profile fields and locale)
```
Compute available slots on the server: doctor_hours minus held appointments, blocks and dates where the daily cap is reached.

Each PATCH action is allowed only for the right role and current status (for example, only the doctor or assistant can `approve` a `pending` request; only the MR can `accept_proposal` on a `counter_proposed` one). Anything else returns 409 or 403.

## 9. Notifications
- **MR:** FCM push for approve, decline, counter-proposal, expiry and cancellation, plus the 1-hour reminder.
- **Language:** the server picks the notification and SMS text from the user's `locale`. Each SMS template needs DLT approval in every language used, so register the Hindi and Marathi versions in week 1 too.
- **Doctor:** SMS through the OTP provider using a DLT-approved template, for example "New MR visit request for Thu 2:20 pm. Review: <link>". Each SMS costs money, so send at most one batched SMS per doctor every 30 minutes for new requests.
- **Browser push for doctors:** optional. It needs a service worker and FCM web setup, works unreliably on mobile browsers and on iPhone Safari only for installed web apps. Don't depend on it.
- **WhatsApp:** only manual `wa.me` share links in the MVP (for example, an MR sharing the doctor's signup link). Automated WhatsApp is out of scope.

## 9a. Directions (Google Maps hand-off)
- The app opens a Google Maps directions link and lets Maps do the rest:
  `https://www.google.com/maps/dir/?api=1&destination=<lat>,<lng>`
  If a doctor has no pin yet, use the address instead: `destination=<clinic name, address, area, city>` (URL-encoded).
- No Maps SDK, API key or cost: this is Google's public Maps URL format, and it opens the Google Maps app on Android when installed.
- Opened from Flutter with `url_launcher` (`launchUrl(uri, mode: LaunchMode.externalApplication)`). Android 11+ needs a `<queries>` entry for `https` VIEW intents in `AndroidManifest.xml`, or `canLaunchUrl` returns false.
- Shown on Today's plan, Doctor detail and Confirm request.
- Doctors set their pin on the Profile page so directions land at the clinic door, not just the street. The pin picker is the only place a map is shown; for the MVP it can be a simple "use my current location" button on the doctor's phone instead of a map widget.

## 10. OTP security
- 6-digit code, stored hashed, valid for 5 minutes, single use (`consumed_at`).
- Max 5 verify attempts per code; after that the code is dead.
- Send limits: 1 per 60 seconds per phone, 5 per hour per phone, 20 per hour per IP. Use Laravel's built-in rate limiter.
- Return the same response whether or not the phone is registered.
- Record consent (`consent_at`, `privacy_policy_version`) at first verification.

## 11. Background jobs
Requires Laravel's scheduler (one cron entry running `schedule:run` every minute) and a queue worker kept alive by Supervisor or systemd. Use the database queue driver for the MVP.

| Job | Frequency |
|---|---|
| Send 1-hour reminders (sets `reminder_sent_at` so none are sent twice) | Every minute |
| Expire unanswered pending requests at slot start | Every minute |
| Batch new-request SMS to doctors | Every 30 minutes |
| Next-morning prompt for unmarked visits | Daily, 8 am IST |

## 12. Screens
- MR app (9): Login/OTP (with language picker), Home (today's plan), Search doctors, Doctor detail and slots, Confirm request, My visits (with accept or reject for suggested times), Visit outcome and note, Profile and settings, Language
- Doctor web (6): Login/OTP, Dashboard (pending requests), Calendar, MR hours settings, Profile, Assistants

## 13. Tech stack
- Flutter (Dio, Riverpod or Provider, url_launcher for opening Google Maps), with Flutter's built-in localization (`flutter_localizations` and ARB files) for English, Hindi and Marathi; Laravel's lang files for server-side text
- PHP 8 with Laravel, MySQL 8 (needed for generated columns and `FOR UPDATE` behaviour as described)
- Firebase Cloud Messaging for push; MSG91 or Twilio for OTP/SMS
- Small VPS with HTTPS, cron and Supervisor

## 14. Build order (6-8 weeks part-time)
| Week | Work |
|---|---|
| 1 | Start DLT registration (sender ID and SMS templates; this can take days to weeks). Schema, OTP auth with rate limits, doctor, assistant and MR profiles |
| 2 | Doctor hours, blocks and slot generation API (with daily cap) |
| 3 | Appointment request, approval, counter-proposal and expiry flow |
| 4 | Doctor web pages, including assistants |
| 5 | Flutter app: search, booking, my visits. Keep all text in ARB files from the start; get Hindi and Marathi translations checked by a native speaker |
| 6 | Notifications, scheduler and queue, reminders, today's plan, visit outcomes |
| 7 | Pilot with the pharmacist friend and 3-5 MRs |
| 8 | Fixes and Play Store prep |

## 15. Decisions made
- **API auth tokens:** Laravel Sanctum. Bearer tokens for the Flutter app; cookie sessions for the doctor web page and admin panel.
- **SMS provider:** MSG91, called with Laravel's HTTP client (no SDK). Our server generates and checks OTPs (`otp_codes` table) and MSG91's Flow API only delivers them; OTPs and doctor notifications use DLT-approved templates in English, Hindi and Marathi. Code it behind an `SmsSender` interface with a `log` driver for local development.
- **Database:** MySQL 8 for development and tests (no SQLite), so the generated-column index and row locking behave as in production. Databases `meetdoc` and `meetdoc_test`.
- **Flutter extras:** `url_launcher` for Google Maps; `flutter_localizations` for languages.

## 16. Success metrics for the pilot
- At least 70% of doctors reply to requests within a day (expired requests count as no reply)
- Each active MR books at least 5 visits a week
- Double bookings are zero (enforced by the database) and no-shows are rare, measured from `no_show` outcomes
- Visits with unknown outcome stay under 20%, so the no-show number can be trusted
- MRs (or their company) say they would pay

## 17. Monetization (after the pilot)
Free for doctors. MRs pay about 199-299 INR per month, or a team plan for a company. Do not charge until weekly usage is proven.

## 18. Compliance notes
- Privacy policy and phone-number consent required; record consent time and policy version
- Store no patient data
- Doctors can opt out of MR visits
- Visit notes are private to the MR who wrote them; doctors, assistants and admins can't read them
