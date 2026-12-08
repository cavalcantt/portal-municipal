import 'package:educacao/educacao.dart';
import 'package:educacao/src/telas/alunos_tela.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:nucleo/nucleo.dart';
import 'package:nucleo_ui/nucleo_ui.dart';

typedef _Par = ({double x, double y});

void main() {
  group('MotorGradeFuncional & ColunaCalculada', () {
    test('analisa CSV com ponto e vírgula, vírgula e tabulação (Excel) com aspas', () {
      final csvPv = MotorGradeFuncional.analisarCsvOuTexto(
        'Codigo;Nome;Saldo\nALM-1;"Caderno; 96 fls";120\nALM-2;Caneta Azul;45',
      );
      expect(csvPv.separador, ';');
      expect(csvPv.colunas, ['Codigo', 'Nome', 'Saldo']);
      expect(csvPv.linhas.length, 2);
      expect(csvPv.linhas.first[1], 'Caderno; 96 fls');

      final tsvExcel = MotorGradeFuncional.analisarCsvOuTexto(
        'Aluno\tFrequencia\tMedia\nAlice\t94,5\t8,4\nLucas\t71,4\t5,2',
      );
      expect(tsvExcel.separador, '\t');
      expect(tsvExcel.linhas[0], ['Alice', '94,5', '8,4']);
      expect(tsvExcel.linhas[1], ['Lucas', '71,4', '5,2']);

      final csvVirgula = MotorGradeFuncional.analisarCsvOuTexto('A,B\n1,2');
      expect(csvVirgula.separador, ',');
      expect(csvVirgula.linhas.single, ['1', '2']);
    });

    test('filtra por múltiplas palavras sem acento e por operadores numéricos', () {
      expect(
        MotorGradeFuncional.correspondeFiltroPalavra(
          'EMEF Prof.ª Clara Carvalho Ferreira',
          null,
          'clara ferreira',
        ),
        isTrue,
      );
      expect(
        MotorGradeFuncional.correspondeFiltroPalavra('Educação Física', null, 'educacao'),
        isTrue,
      );
      expect(MotorGradeFuncional.correspondeFiltroPalavra('86,2%', 86.2, '>=85'), isTrue);
      expect(MotorGradeFuncional.correspondeFiltroPalavra('86,2%', 86.2, '<80'), isFalse);
      expect(MotorGradeFuncional.correspondeFiltroPalavra('42', 42.0, '10..50'), isTrue);
      expect(MotorGradeFuncional.correspondeFiltroPalavra('95', 95.0, '10..50'), isFalse);
    });

    test('calcula soma, média, mínimo, máximo, mediana e contagem', () {
      final res = MotorGradeFuncional.calcularAgregacao([10.0, 40.0, null, 20.0, 30.0]);
      expect(res, isNotNull);
      expect(res!.soma, 100.0);
      expect(res.media, 25.0);
      expect(res.minimo, 10.0);
      expect(res.maximo, 40.0);
      expect(res.mediana, 25.0);
      expect(res.contagem, 4);
    });

    test('executa cálculos básicos e trata divisão por zero', () {
      final cols = {
        'a': ColunaGrade<_Par>(chave: 'a', titulo: 'A', texto: (r) => '${r.x}', numero: (r) => r.x),
        'b': ColunaGrade<_Par>(chave: 'b', titulo: 'B', texto: (r) => '${r.y}', numero: (r) => r.y),
      };

      const item = (x: 50.0, y: 10.0);
      const zero = (x: 50.0, y: 0.0);

      expect(const ColunaCalculada<_Par>(chave: 'c1', titulo: 'Soma', chaveA: 'a', chaveB: 'b', operacao: OperacaoCalculo.adicao).calcular(item, cols), 60.0);
      expect(const ColunaCalculada<_Par>(chave: 'c2', titulo: 'Sub', chaveA: 'a', chaveB: 'b', operacao: OperacaoCalculo.subtracao).calcular(item, cols), 40.0);
      expect(const ColunaCalculada<_Par>(chave: 'c3', titulo: 'Mul', chaveA: 'a', constanteB: 2, operacao: OperacaoCalculo.multiplicacao).calcular(item, cols), 100.0);
      expect(const ColunaCalculada<_Par>(chave: 'c4', titulo: 'Div', chaveA: 'a', chaveB: 'b', operacao: OperacaoCalculo.divisao).calcular(item, cols), 5.0);
      expect(const ColunaCalculada<_Par>(chave: 'c5', titulo: 'Pct', chaveA: 'b', chaveB: 'a', operacao: OperacaoCalculo.percentual).calcular(item, cols), 20.0);
      expect(const ColunaCalculada<_Par>(chave: 'c6', titulo: 'Div0', chaveA: 'a', chaveB: 'b', operacao: OperacaoCalculo.divisao).calcular(zero, cols), isNull);
    });
  });

  group('VisaoDados & GradeFuncional (Widget)', () {
    Widget embrulho(Widget tela) => ProviderScope(
          overrides: [hojeProvider.overrideWithValue(DateTime(2026, 11, 26, 9))],
          child: MaterialApp.router(
            routerConfig: GoRouter(
              routes: [
                GoRoute(path: '/', builder: (_, _) => Scaffold(body: tela)),
              ],
            ),
          ),
        );

    testWidgets('alterna Cards para Grid, ordena, filtra por palavra e cicla agregação em AlunosTela', (tester) async {
      tester.view.physicalSize = const Size(1600, 3200);
      tester.view.devicePixelRatio = 1;
      tester.platformDispatcher.accessibilityFeaturesTestValue = const FakeAccessibilityFeatures(disableAnimations: true);
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);

      await tester.pumpWidget(embrulho(const AlunosTela()));
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.byTooltip('Ver em grade (planilha)'));
      await tester.tap(find.byTooltip('Ver em grade (planilha)'));
      await tester.pumpAndSettle();

      expect(find.byType(GradeFuncional<Aluno>), findsOneWidget);
      expect(find.text('Importar CSV'), findsOneWidget);
      expect(find.text('Cálculos'), findsOneWidget);
      expect(find.textContaining('Média:'), findsWidgets);

      // Ordena coluna Aluno crescente -> decrescente
      await tester.tap(find.text('Aluno'));
      await tester.pumpAndSettle();
      expect(find.byIcon(Icons.arrow_upward_rounded), findsWidgets);

      await tester.tap(find.text('Aluno'));
      await tester.pumpAndSettle();
      expect(find.byIcon(Icons.arrow_downward_rounded), findsWidgets);

      // Cicla agregação no rodapé da coluna Frequência (%) (de Média -> Mínimo)
      final rodapeMedia = find.textContaining('Média: 88,').first;
      await tester.ensureVisible(rodapeMedia);
      await tester.tap(rodapeMedia);
      await tester.pumpAndSettle();
      expect(find.textContaining('Mínimo:'), findsWidgets);

      // Filtra por palavra diretamente no campo da coluna Aluno
      final campoAluno = find.widgetWithText(TextField, 'Palavra...').at(1);
      await tester.enterText(campoAluno, 'Alice');
      await tester.pumpAndSettle();
      expect(find.text('Aluno: "Alice"'), findsOneWidget);
      expect(find.textContaining('Alice'), findsWidgets);
    });

    testWidgets('importa modelo CSV e adiciona coluna calculada em AlmoxarifadoTela', (tester) async {
      tester.view.physicalSize = const Size(1440, 1000);
      tester.view.devicePixelRatio = 1;
      tester.platformDispatcher.accessibilityFeaturesTestValue = const FakeAccessibilityFeatures(disableAnimations: true);
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);

      await tester.pumpWidget(embrulho(const AlmoxarifadoTela()));
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.byTooltip('Ver em grade (planilha)'));
      await tester.tap(find.byTooltip('Ver em grade (planilha)'));
      await tester.pumpAndSettle();

      expect(find.text('4 de 4 reg.'), findsOneWidget);

      // Abre Importar CSV, carrega exemplo e confirma importação
      await tester.tap(find.text('Importar CSV'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Carregar modelo CSV'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Importar 2 registros'));
      await tester.pumpAndSettle();

      expect(find.text('6 de 6 reg.'), findsOneWidget);
      expect(find.text('Caderno Brochura Capa Dura 96 fls'), findsOneWidget);

      // Abre Calculadora fx e adiciona coluna calculada
      await tester.tap(find.text('Cálculos'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Adicionar coluna'));
      await tester.pumpAndSettle();

      expect(find.text('1 cálculo'), findsOneWidget);
      expect(find.textContaining('fx '), findsOneWidget);
    });
  });
}
