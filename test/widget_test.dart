// Smoke test: the app boots into the Universe with the bottom tab bar.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:horizon/app/app.dart';

void main() {
  testWidgets('Horizon boots into the Universe shell', (WidgetTester tester) async {
    await tester.pumpWidget(const ProviderScope(child: HorizonApp()));
    await tester.pump();

    // Bottom tab labels are present.
    expect(find.text('Universe'), findsWidgets);
    expect(find.text('Dashboard'), findsWidgets);
    expect(find.text('Settings'), findsWidgets);
  });
}
