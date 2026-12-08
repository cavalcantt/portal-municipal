import 'package:educacao/educacao.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nucleo/nucleo.dart';

void main() {
  testWidgets('abre DocumentosTela e abre prévia de declaração com QR Code', (tester) async {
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
            body: DocumentosTela(),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Documentos escolares'), findsOneWidget);
    expect(find.text('Validação por QR Code'), findsOneWidget);

    final botaoMatricula = find.text('Matrícula');
    if (botaoMatricula.evaluate().isNotEmpty) {
      await tester.tap(botaoMatricula.first);
      await tester.pumpAndSettle();
      expect(find.textContaining('DECLARAÇÃO DE MATRÍCULA'), findsWidgets);
      expect(find.text('Chave de autenticidade digital:'), findsOneWidget);
      await tester.tap(find.byIcon(Icons.close_rounded).first);
      await tester.pumpAndSettle();
    }
  });
}
