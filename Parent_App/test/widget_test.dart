// Smoke test for the test shell app.

import 'package:flutter_test/flutter_test.dart';

import 'package:netrack_chatroom/main.dart';

void main() {
  testWidgets('App builds, shows branding, then boots into parent shell',
      (WidgetTester tester) async {
    await tester.pumpWidget(const TestShellApp());
    await tester.pump(const Duration(milliseconds: 100));

    // Launch screen branding
    expect(find.text('ECareAfrica'), findsOneWidget);

    // Let the 2.2 s boot timer fire (auth disabled → parent shell)
    await tester.pump(const Duration(seconds: 3));
    await tester.pump(const Duration(seconds: 1));

    // Attendance dashboard is the first tab of the parent shell
    expect(find.text('CURRENT ATTENDANCE'), findsOneWidget);
    expect(find.text('Dashboard'), findsOneWidget);
    expect(find.text('Calendar'), findsOneWidget);
  });
}
