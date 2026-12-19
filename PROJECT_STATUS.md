# Project status

## Included
- Flutter/Dart application source and Material 3 forest-green theme.
- Firebase Authentication email/password member registration and role-specific login.
- Firestore profile lookup and active-role verification.
- Firestore streams for books, librarian member directory, borrowing records and reservations.
- Firestore create operations for books, members and reservations.
- Firestore security rules starter.
- Supplied Firebase Android client configuration in `firebase-config/google-services.json`.
- Windows PowerShell setup script to generate Android platform files and copy the Firebase configuration.

## Still required before running
- Run `setup_android_firebase.ps1` from the project root.
- Run `flutterfire configure` for the supplied Firebase project.
- Enable Email/Password and create Firestore in Firebase Console.
- Publish and test `firestore.rules`.

## Not yet complete / not production verified
- Atomic issue/return inventory transactions.
- Fine calculation/settlement workflow.
- Complete reporting.
- Trusted Cloud Functions for privileged inventory/fine workflows.
- Full security-rule emulator tests and device build verification.

The assistant environment cannot run the Flutter Android build. Run `flutter analyze` and `flutter run` on the Windows development machine and resolve any SDK-specific diagnostics there.
