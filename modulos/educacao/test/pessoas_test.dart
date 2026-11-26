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
  test('regra de negócio: sugestão automática encontra docente com horas livres', () {
    const servs = [
      ProfessorServidor(
        id: 'p2', codigo: 'M1', nome: 'Marcos', cargo: 'PEB II', disciplina: 'Matemática',
        vinculo: VinculoFuncional.efetivo, docente: true, escolaId: 'e1', escolaNome: 'EMEB',
        cargaContratada: 40, cargaAlocada: 26, acumuloCargo: null, statusAcumulo: 'Não possui',
        pontuacao: 90, tempoServicoAnos: 10, titulos: 1, turmasAtribuidas: ['7A'],
      ),
    ];
    const vagas = [
      TurmaVagaAtribuicao(id: 'v1', codigo: 'V1', escolaNome: 'EMEB', turma: '8B', disciplina: 'Matemática', aulasSemanais: 10, turno: 'Tarde'),
    ];
    final sugs = sugerirLotacaoAutomatica(servs, vagas);
    expect(sugs, hasLength(1));
    expect(sugs.first.servidorId, 'p2');
  });

  testWidgets('renderiza telas 020 a 024 do grupo Pessoas', (tester) async {
    await _abrirTela(tester, const ProfessoresTela());
    expect(find.text('Professores e lotação'), findsOneWidget);

    await _abrirTela(tester, const AtribuicaoTela());
    expect(find.text('Atribuição de aulas e substituições'), findsOneWidget);

    await _abrirTela(tester, const PontoServidoresTela());
    expect(find.text('Frequência dos servidores & Ficha 100'), findsOneWidget);

    await _abrirTela(tester, const SelecaoRemocaoTela());
    expect(find.text('Seleção, cadastro reserva e remoção'), findsOneWidget);

    await _abrirTela(tester, const FormacaoTela());
    expect(find.text('Formação continuada'), findsOneWidget);
  });
}
