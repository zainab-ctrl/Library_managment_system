# Air University Kamra Campus Library Management System

Flutter Android project with Firebase Authentication, Cloud Firestore, Provider, and a forest-green Material 3 university interface.

## Start here

Read `FIREBASE_SETUP.md`. On Windows, run `setup_android_firebase.ps1` from the project root to generate the missing Android platform folder and copy the supplied Firebase Android configuration. Then run `flutterfire configure`, enable Email/Password authentication, create Firestore, publish reviewed rules, and run `flutter pub get` / `flutter run`.

## Roles

- Member: registers through the app and receives a `member` role.
- Librarian: must be provisioned by an administrator in Firebase Authentication and `users/{uid}` Firestore document. Public registration cannot create librarian privileges.

## Current implementation scope

Firebase login/registration and role checks are implemented. Catalogue, librarian member directory, borrowing-record and reservation streams are connected to Firestore. Book/member creation and member reservation requests write to Firestore. The full secure issue/return transaction workflow, fine settlement, reporting and Cloud Functions remain follow-up implementation work; see `PROJECT_STATUS.md`.

Do not place Firebase service-account credentials in this mobile app.
