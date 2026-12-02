import 'package:court_queue/main.dart' as app;
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('CourtQueue starts on Sessions', (tester) async {
    app.main();
    await tester.pumpAndSettle();

    expect(find.byType(ProviderScope), findsOneWidget);
    expect(find.widgetWithText(AppBar, 'Sessions'), findsOneWidget);
  });
}
