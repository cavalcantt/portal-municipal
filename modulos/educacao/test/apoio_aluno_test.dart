import 'package:educacao/educacao.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nucleo/nucleo.dart';

Future<void> _abrirTela(WidgetTester tester, Widget tela) async {
  tester.view.physicalSize = const Size(1440, 1000);
  tester.view.devicePixelRatio = 1;
  tester.platformDispatcher.accessibilityFeaturesTestValue = const FakeAccessibilityFeatures(disableAnimations: true);
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);

  await tester.pumpWidget(
    ProviderScope(
      overrides: [hojeProvider.overrideWithValue(DateTime(2026, 11, 26, 9))],
      child: MaterialApp(home: Scaffold(body: tela)),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('renderiza Alimentação (026), Uniformes/Material (027) e Biblioteca (028)', (tester) async {
    await _abrirTela(tester, const AlimentacaoTela());
    expect(find.text('Alimentação escolar (Merenda PNAE)'), findsOneWidget);
    await tester.tap(find.text('Estoque por Escola'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Arroz Agulhinha'), findsOneWidget);

    await _abrirTela(tester, const UniformesMaterialTela());
    expect(find.text('Uniformes e material escolar'), findsOneWidget);

    await _abrirTela(tester, const BibliotecaTela());
    expect(find.text('Biblioteca escolar'), findsOneWidget);
    expect(find.text('Emprestar por QR'), findsOneWidget);
  });
}
