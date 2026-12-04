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
  testWidgets('renderiza Supervisão (032), Avaliações (033) e Conselhos com AbasPasta (034)', (tester) async {
    await _abrirTela(tester, const SupervisaoTela());
    expect(find.text('Supervisão escolar e planejamento'), findsOneWidget);

    await _abrirTela(tester, const AvaliacoesTela());
    expect(find.text('Avaliações e simulados'), findsOneWidget);

    await _abrirTela(tester, const ConselhosTela());
    expect(find.text('Conselhos e comitês'), findsOneWidget);
    expect(find.text('CAE · Merenda'), findsOneWidget);
  });
}
