# VASOOL PRO

Tamil-first production loan collection management app for Tamil Nadu finance businesses.

## Features

- **Tamil-first UI** (English optional in Settings)
- **Offline-first** SQLite + Hive with background sync queue
- **Loan engine** — 25% interest, weekly installments auto-generated
- **Quick Pay** — record collection in under 5 seconds
- **PDF receipts** with QR code, print, WhatsApp share
- **Dashboard** with charts (collection growth, area performance)
- **Roles** — Admin & Collector
- **Material 3** light/dark themes
- Firebase-ready (Auth, FCM, Analytics, Storage, Firestore)

## Default Login

| Role | Username | Password |
|------|----------|----------|
| Admin | `admin` | `admin123` |
| Collector | `collector1` | `collector123` |

## Prerequisites

- Flutter SDK 3.16+ (stable channel)
- Android Studio / Xcode for mobile builds
- Firebase project (optional for sync; app works fully offline)

## Setup

```bash
cd f:\vasool_pro
flutter pub get
```

### Firebase (optional)

1. Create a Firebase project at [Firebase Console](https://console.firebase.google.com)
2. Install FlutterFire CLI: `dart pub global activate flutterfire_cli`
3. Run: `flutterfire configure`
4. Replace placeholder in `lib/core/services/firebase_service.dart` if needed

### Google Maps (optional)

Add API key to `android/app/src/main/AndroidManifest.xml`:

```xml
<meta-data
    android:name="com.google.android.geo.API_KEY"
    android:value="YOUR_KEY"/>
```

## Run

```bash
flutter run
```

## Build APK (Release)

```bash
flutter build apk --release
```

Output: `build/app/outputs/flutter-apk/app-release.apk`

## Build App Bundle (Play Store)

```bash
flutter build appbundle --release
```

Output: `build/app/outputs/bundle/release/app-release.aab`

## Project Structure

```
lib/
├── core/           # Theme, router, database, services, widgets
├── data/           # Models, repositories, datasources
├── features/       # Feature-first modules
│   ├── auth/
│   ├── collection/
│   ├── customers/
│   ├── dashboard/
│   ├── expense/
│   ├── loans/
│   ├── areas/
│   ├── reports/
│   └── settings/
├── app.dart
└── main.dart
```

## Business Formula

```
Total Repayment = Loan Amount × (1 + Interest% / 100)
Weekly Installment = Total Repayment ÷ Weeks

Example: ₹1000 @ 25% for 10 weeks → ₹1250 total → ₹125/week
```

## Database Tables

`users`, `collectors`, `areas`, `customers`, `loans`, `installments`, `collections`, `expenses`, `notifications`, `audit_logs`, `documents`, `settings`, `sync_queue`

## License

Proprietary — VASOOL PRO
