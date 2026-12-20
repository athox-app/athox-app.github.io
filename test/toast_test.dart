import 'package:athox/core/toast.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('dos avisos seguidos no dejan ninguno pegado', (tester) async {
    final nav = GlobalKey<NavigatorState>();
    await tester.pumpWidget(
      MaterialApp(navigatorKey: nav, home: const Scaffold()),
    );
    final overlay = nav.currentState!.overlay!;
    showToast(overlay, 'uno');
    showToast(overlay, 'dos');
    await tester.pump();
    expect(find.text('uno'), findsNothing);
    expect(find.text('dos'), findsOneWidget);
    await tester.pumpAndSettle();
    expect(find.text('dos'), findsNothing);
  });
}
