# CMU FindIt Mobile App

Flutter + Dart mobile application for **CMU FindIt: Campus Lost and Found Management System** (Central Mindanao University — BSIT-3C).

## Entry Points
- **User App (Students, Faculty, Staff):** `lib/main.dart`
- **Admin App (Campus Security & Staff):** `lib/main_admin.dart`

## Run & Build
```powershell
flutter pub get

# User app
flutter run
flutter build apk

# Admin app
flutter run -t lib/main_admin.dart
flutter build apk -t lib/main_admin.dart
```

## Backend Mode
- **Mock / Demo Mode:** Runs automatically with seeded CMU data when placeholder Supabase credentials are present.
- **Live Supabase Mode:** Set `supabaseUrl` and `supabaseAnonKey` in `lib/main.dart` and `lib/main_admin.dart`.

## Verification
```powershell
flutter analyze
flutter test
```
