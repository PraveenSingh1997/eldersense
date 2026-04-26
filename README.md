# ElderSense — Elderly App (MVP)

A production-ready Flutter app that keeps an eye on elderly users and alerts
their family when something goes wrong.

> This repo contains the **Elderly (primary) app** only. The Family companion
> app can later live alongside this one in a monorepo and share the `domain/`
> and `data/models/` layers.

## Features

- **SOS button** – giant, always-visible button with a 10-second cancel
  countdown and voice confirmation via TTS.
- **Voice trigger** – continuously listens for phrases like "help me" /
  "emergency" using on-device speech-to-text.
- **Fall detection** – free-fall + impact heuristic over the accelerometer
  (`sensors_plus`). Tunable thresholds in `AppConstants`.
- **Inactivity monitoring** – raises an alert if no motion is seen for 4 hours
  (configurable).
- **Firebase** – Auth (phone), Firestore (users / alerts / activity logs),
  FCM (per-device tokens, foreground notifications). A Cloud Function is
  expected server-side to fan out alerts to family contacts.

## Architecture

Clean architecture + MVVM on top of Riverpod:

```
lib/
├── core/          # constants, theme, router, shared utilities, failures
├── domain/        # pure-Dart entities + repository contracts
├── data/          # Firebase-backed repository implementations + mappers
├── services/      # sensors, voice, location, Firebase helpers, coordinator
├── providers/     # Riverpod wiring (DI)
├── presentation/  # Riverpod viewmodels + screens + widgets
├── app.dart       # MaterialApp.router
└── main.dart      # Firebase init, permission bootstrap, ProviderScope
```

The **`EmergencyCoordinator`** (`services/emergency/`) is the central nervous
system: it owns the fall, inactivity, and voice streams and funnels each
trigger into `AlertRepository.raiseAlert`. A single instance is scoped per
user via `emergencyCoordinatorProvider.family`.

## Getting started

```bash
# 1. Install Flutter >= 3.19 and Dart >= 3.3
flutter --version

# 2. Fetch dependencies
flutter pub get

# 3. Configure Firebase for your project
dart pub global activate flutterfire_cli
flutterfire configure   # regenerates lib/firebase_options.dart

# 4. Run on a connected device (sensors need a real device)
flutter run
```

### Required native setup

**Android** — `android/app/build.gradle` must:

- set `minSdkVersion 23` (for `speech_to_text` + `geolocator`)
- enable `multiDexEnabled true`

**iOS** — run `cd ios && pod install` after adding Firebase.

## Firestore schema (suggested)

```
users/{uid}
  name, phone, photoUrl, familyContactIds[]
users/{uid}/family_contacts/{contactId}
  name, phone, fcmToken, relation, notifyOnSos, notifyOnFall, notifyOnInactivity
users/{uid}/devices/{fcmToken}
  token, platform, updatedAt
alerts/{alertId}
  userId, type, status, createdAt, latitude, longitude, note, acknowledgedBy
activity_logs/{logId}
  userId, kind, timestamp, metadata{}
```

### Server-side fan-out (not included)

A Firestore trigger on `alerts/{alertId}` should:

1. Load the user's `family_contacts` subcollection.
2. For each contact with the matching `notifyOn*` flag set, send an FCM
   message to the contact's device and (optionally) an SMS via Twilio.
3. Write back `status: sent` / `dispatchedAt`.

## Tunables

All in `lib/core/constants/app_constants.dart`:

| Constant | Purpose | Default |
|----------|---------|---------|
| `fallImpactThreshold` | Minimum |a| to register impact | `28 m/s²` |
| `freeFallThreshold`   | |a| below this counts as free-fall | `3 m/s²` |
| `fallWindowMs`        | Max gap between free-fall and impact | `1200 ms` |
| `inactivityTimeout`   | No-motion window that raises an alert | `4 h` |
| `sosCancelWindow`     | SOS countdown before firing | `10 s` |
| `sosPhrases`          | Voice trigger phrases | `help me`, `help help`, `emergency`, `call family` |

## Next steps

- Wire a Cloud Function for alert fan-out (FCM + SMS).
- Add foreground-service wrapper around voice listening on Android for
  reliable background operation.
- Build the Family companion app against the same `domain/` and Firestore
  schema.
- Add integration tests for `FallDetectionService` using canned sensor
  streams.
