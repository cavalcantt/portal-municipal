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
  testWidgets('renderiza Comunicação (035), VAAR (036), Relatórios (037), Acessos (038) e Facial (039)', (tester) async {
    await _abrirTela(tester, const ComunicacaoTela());
    expect(find.text('Comunicação, eventos e APM'), findsOneWidget);

    await _abrirTela(tester, const VaarEducacensoTela());
    expect(find.text('VAAR e Educacenso (INEP / SED-SP)'), findsOneWidget);

    await _abrirTela(tester, const RelatoriosTela());
    expect(find.text('Relatórios oficiais'), findsOneWidget);

    await _abrirTela(tester, const AcessosTela());
    expect(find.text('Perfis de acesso e auditoria'), findsOneWidget);

    await _abrirTela(tester, const ReconhecimentoFacialTela());
    expect(find.text('Reconhecimento facial e portaria'), findsOneWidget);
    expect(find.textContaining('Conformidade LGPD'), findsOneWidget);
  });
}
