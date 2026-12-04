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
  test('regra de negócio: impede agendamento conflitante no mesmo espaço e horário', () {
    final dia = DateTime(2026, 11, 26);
    final existentes = [
      AgendamentoEspaco(id: '1', espaco: 'Quadra', escolaNome: 'EMEB A', solicitante: 'Prof', data: dia, horaInicio: 9, horaFim: 11, finalidade: 'Aula'),
    ];
    final conflito = AgendamentoEspaco(id: '2', espaco: 'Quadra', escolaNome: 'EMEB A', solicitante: 'Prof 2', data: dia, horaInicio: 10, horaFim: 12, finalidade: 'Jogo');
    final livre = AgendamentoEspaco(id: '3', espaco: 'Quadra', escolaNome: 'EMEB A', solicitante: 'Prof 2', data: dia, horaInicio: 14, horaFim: 16, finalidade: 'Jogo');

    expect(temConflitoAgendamento(existentes, conflito), isTrue);
    expect(temConflitoAgendamento(existentes, livre), isFalse);
  });

  testWidgets('renderiza Almoxarifado (029), Manutenção/Espaços (030) e Qualidade (031)', (tester) async {
    await _abrirTela(tester, const AlmoxarifadoTela());
    expect(find.text('Almoxarifado e patrimônio'), findsOneWidget);

    await _abrirTela(tester, const ManutencaoEspacosTela());
    expect(find.text('Manutenção, infraestrutura e espaços'), findsOneWidget);

    await _abrirTela(tester, const QualidadeServicosTela());
    expect(find.text('Qualidade dos serviços'), findsOneWidget);
  });
}
