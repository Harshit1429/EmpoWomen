# EmpoWer — Women's Safety App (Full Rebuild)

A complete Flutter safety application built from scratch with clean
architecture (`data` / `presentation` / `core` layers) and GetX state
management, wired end-to-end to Firebase.

## Features implemented

**Core (as requested)**
- Shake-to-trigger SOS (accelerometer, requires 3 hard shakes in 1.5s to avoid false positives)
- One-tap / hold-to-confirm SOS button on the home screen
- Instant live location sharing to trusted contacts (SMS with Google Maps link + Firestore for in-app tracking)
- One-tap dial to Police, Women's Helpline, Ambulance, Fire, and National Emergency numbers
- 5-second cancellable countdown before any auto-triggered SOS fires (shake/voice), to prevent false alarms

**Extended safety features**
- Fake incoming call (instant or scheduled) with ringtone + vibration
- Live location tracking for the duration of an SOS (updates every ~15m of movement)
- Automatic audio + video evidence recording during SOS, uploaded to Firebase Storage
- Voice-activated SOS ("help me", "emergency" — configurable trigger phrases)
- Geofencing wrapper (`GeofenceWrapperService`) for safe-zone alerts
- Offline-safe: SMS fallback works without an internet connection
- Community safety map: anonymous incident reporting + nearby-incident markers
- Trusted contacts management with priority ordering and per-contact notification toggles
- Medical profile (blood group, medical notes) shared with responders during SOS
- Dark mode, adjustable shake sensitivity, language toggle scaffold (EN/HI)
- Server-side Cloud Function for push-notification fanout to contacts who also use the app

## Project structure

```
lib/
  core/            constants, theme
  data/
    models/        UserModel, TrustedContactModel, SosAlertModel, IncidentModel
    services/      one service per capability (auth, location, shake, sos, evidence, etc.)
    repositories/  Firestore-backed repositories (contacts, incidents)
  presentation/
    controllers/   GetX controllers (Auth, Sos, Contacts, Settings, Incident)
    screens/       one folder per feature area
    widgets/       reusable UI (SosButton, QuickActionTile, EmergencyContactTile)
  app/
    bindings.dart  registers all permanent controllers at startup
  main.dart
functions/         Firebase Cloud Functions (Node.js) for server-side SOS fanout
firestore.rules    security rules
android/           manifest with every safety-related permission
```

## Setup required before running

1. **Flutter**: `flutter pub get`
2. **Firebase**: run `flutterfire configure` in the project root — this generates
   `lib/firebase_options.dart`. Then in `lib/main.dart`, change:
   ```dart
   await Firebase.initializeApp();
   ```
   to:
   ```dart
   await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
   ```
3. **Google Maps**: add your Maps SDK API key to
   `android/app/src/main/AndroidManifest.xml` (a `<meta-data>` entry for
   `com.google.android.geo.API_KEY`) and to `ios/Runner/AppDelegate.swift`.
4. **Cloud Functions**: `cd functions && npm install && firebase deploy --only functions`
5. **Firestore rules**: `firebase deploy --only firestore:rules`
6. **Assets**: add a `ringtone.mp3` to `assets/audio/` for the fake call feature (a
   placeholder path is already wired up in `FakeCallService`).
7. **Android minSdkVersion**: set to at least 21 in `android/app/build.gradle` (23+ recommended
   for the background service and camera plugins).

## Notes on what's stubbed vs. production-ready

- All UI screens, controllers, models, and service logic are fully implemented and functional.
- The Cloud Function `escalateStaleAlerts` is a stub — wire it to your own escalation policy
  (e.g. call a monitoring webhook) before relying on it.
- Firestore rules cover owner-only access to SOS alerts; if you want trusted contacts to view
  a live SOS map *inside* the app (rather than via the SMS-shared Google Maps link), you'll need
  to add a contact-verification scheme (e.g. a signed share token) before opening that up.
- Voice activation and background shake detection are real battery/permission trade-offs — both
  are off by default and surfaced as opt-in toggles in Settings, as agreed.

## Suggested next steps

- Add biometric app-lock so the app can't be casually opened by someone else.
- Add a "safe walk" timer (contacts notified automatically if you don't check in by an ETA).
- iOS-specific permission strings (`Info.plist`) for camera/mic/location — Android is fully wired,
  iOS entitlements should be added if you're targeting iPhone too.
