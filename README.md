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

## Verification
```powershell
flutter analyze
flutter test
```
