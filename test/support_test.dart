import 'package:athox/features/care/support_quiz.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'app_test.dart' show capture, scrollTo;
import 'screens_test.dart' show loadFonts;

void main() {
  setUpAll(loadFonts);

  testWidgets('cada tema y cada caso llegan a un plan', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(320, 640);
    addTearDown(tester.view.reset);
    final key = GlobalKey();
    for (final topic in topics) {
      for (final detail in topic.cases.keys) {
        await tester.pumpWidget(
          RepaintBoundary(
            key: key,
            child: MaterialApp(
              theme: ThemeData.dark(),
              home: SupportQuiz(key: ValueKey(detail)),
            ),
          ),
        );
        for (final answer in [
          topic.title,
          detail,
          'Meses',
          'Mucho',
          'No, a nadie',
          'Sí, ahora',
        ]) {
          await tester.pumpAndSettle();
          await scrollTo(tester, find.text(answer));
          await tester.tap(find.text(answer));
        }
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull, reason: detail);
        // Con riesgo, lo urgente sale lo primero.
        expect(find.textContaining('es urgente'), findsOneWidget);
      }
    }
    await capture(tester, key, 's-plan');
  });
}
