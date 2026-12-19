import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:air_university_library/main.dart';

void main() {
  testWidgets('Firebase setup screen displays configuration instructions',
      (tester) async {
    await tester.pumpWidget(const LibraryApp(firebaseReady: false));

    expect(find.text('Firebase setup required'), findsOneWidget);
    expect(find.text('Configure Firebase before running the application.'),
        findsOneWidget);
    expect(find.text('Run: flutterfire configure'), findsOneWidget);
  });

  testWidgets('Firebase setup screen shows library icon', (tester) async {
    await tester.pumpWidget(const LibraryApp(firebaseReady: false));

    expect(find.byIcon(Icons.local_library), findsOneWidget);
  });
}
