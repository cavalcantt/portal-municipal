import 'package:educacao/educacao.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nucleo/nucleo.dart';

void main() {
  testWidgets('abre CalendarioTela e confere cumprimento dos 200 dias da LDB', (tester) async {
    tester.view.physicalSize = const Size(1440, 1000);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.accessibilityFeaturesTestValue = const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          hojeProvider.overrideWithValue(DateTime(2026, 11, 26, 9)),
        ],
        child: const MaterialApp(
          home: Scaffold(
            body: CalendarioTela(),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Calendário letivo'), findsOneWidget);
    expect(find.text('Dias letivos previstos'), findsOneWidget);
    expect(find.textContaining('plena conformidade com a LDB 9.394/96'), findsOneWidget);

    await tester.tap(find.text('Como funciona'));
    await tester.pumpAndSettle();
    expect(find.text('Passo 1 de 4'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.close_rounded));
    await tester.pumpAndSettle();
  });
}
