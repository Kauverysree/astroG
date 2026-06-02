// Basic smoke test: the app boots and renders the splash brand wordmark.
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:astrog/main.dart';

void main() {
  testWidgets('App boots and shows brand wordmark', (WidgetTester tester) async {
    await tester.pumpWidget(const ProviderScope(child: AstroGApp()));
    await tester.pump(); // first frame

    expect(find.text('ASTRO-G'), findsOneWidget);

    // Consume the 2.5s navigation timer and the 0.5s inner delay so the
    // test ends with no pending dart Timers (pumpAndSettle is avoided
    // because the splash _spin ticker repeats and would time it out).
    await tester.pump(const Duration(milliseconds: 2501));
    await tester.pump(const Duration(milliseconds: 501));
    // Let _navigate's async chain complete (platform mocks resolve synchronously).
    await tester.pump();
    await tester.pump();
    await tester.pump();
  });
}
