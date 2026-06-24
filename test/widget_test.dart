// This is a basic Flutter widget test for S-PARK.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter_test/flutter_test.dart';
import 'package:spark_rpl/main.dart';

void main() {
  testWidgets('S-PARK Login View Smoke Test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const SParkApp());

    // Verify that our login page elements are shown
    expect(find.text('S-PARK'), findsOneWidget);
    expect(find.text('Email Pengguna'), findsOneWidget);
    expect(find.text('Kata Sandi'), findsOneWidget);
    expect(find.text('MASUK'), findsOneWidget);
  });
}
