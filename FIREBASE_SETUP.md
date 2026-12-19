# Air University Kamra Campus — Library Management System

This Flutter project uses Firebase Authentication and Cloud Firestore.

## Firebase project configuration supplied

- Firebase project ID: `air-university-library-b5058`
- Android package: `com.example.air_university_library`
- Android Firebase app ID: `1:859377121300:android:0fd1e61476a27c9a584f01`

The supplied Android client configuration is stored at `firebase-config/google-services.json`. It is copied into `android/app/google-services.json` by the setup script.

## First-time setup on Windows

1. Extract the ZIP.
2. Open the extracted `Air_University_Library_Management_System` folder in Android Studio.
3. Open Terminal and make sure the current directory contains `pubspec.yaml`.
4. Run:

```powershell
Set-ExecutionPolicy -Scope Process -ExecutionPolicy Bypass
.\setup_android_firebase.ps1
```

5. Configure FlutterFire (this configures the native Google Services Gradle plugin and generates FlutterFire options):

```powershell
dart pub global activate flutterfire_cli
flutterfire configure
```

Select the existing Firebase project `air-university-library-b5058` and Android app `com.example.air_university_library`.

6. In Firebase Console, enable **Authentication → Sign-in method → Email/Password**.
7. Create a **Cloud Firestore** database.
8. Publish the reviewed rules from `firestore.rules`.
9. Run:

```powershell
flutter clean
flutter pub get
flutter analyze
flutter run
```

## Member account

On the login screen choose **Member** → **New member? Create an account**. Registration creates a Firebase Authentication account and a `users/{uid}` Firestore profile with role `member` and status `active`.

## Librarian account

Librarian registration is intentionally not public.

1. In Firebase Console → Authentication → Users, create the librarian account with email/password.
2. Copy its Firebase UID.
3. In Firestore create `users/{UID}` (document ID must be exactly the UID).
4. Add fields:
   - `uid` (string): same Firebase UID
   - `fullName` (string): librarian name
   - `email` (string): librarian email
   - `role` (string): `librarian`
   - `status` (string): `active`
   - `createdAt` (timestamp): current timestamp

Choose **Librarian** on the login screen to sign in.

## Firestore collections currently used

- `users`: authentication profiles and roles
- `books`: catalogue
- `members`: librarian-managed member directory
- `borrowRecords`: borrowing records
- `reservations`: member book requests
- `fines`: fine records
- `appSettings`: library settings

## Scope and verification

The project includes Firebase sign-in/registration, role checks, Firestore-backed book/member/reservation streams, and book/member/reservation create operations. The current UI still needs the complete issue/return transaction workflow, fine settlement, reports, and production Cloud Functions. Those operations must be completed and tested before treating this as a production library system.

The archive supplied originally did not include native Android platform files. The included PowerShell setup script generates them using the Flutter SDK installed on your Windows machine. No Java/Kotlin/Gradle versions have been manually overridden by this package.

Never publish service-account credentials. The `google-services.json` file is Android client configuration, not an admin credential. Protect librarian role assignment using trusted administrative access and Firestore rules.
