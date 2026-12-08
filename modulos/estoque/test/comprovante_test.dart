import 'package:cadastros/cadastros.dart';
import 'package:estoque/src/dominio/movimento.dart';
import 'package:estoque/src/widgets/comprovante.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

Future<void> abrirComprovante(WidgetTester tester, Movimento m) async {
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      child: MaterialApp(
        home: Scaffold(
          body: Consumer(
            builder: (context, ref, _) => TextButton(onPressed: () => mostrarComprovante(context, ref, m), child: const Text('abrir')),
          ),
        ),
      ),
    ),
  );
  await tester.tap(find.text('abrir'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('comprovante no celular: concordância, quantidade curta e fecha no Pronto', (tester) async {
    await abrirComprovante(tester, Movimento(id: 'AJ-0001', tipo: TipoMovimento.ajuste, item: '23', quantidade: -3, quando: DateTime(2026, 11, 27, 15), quem: 'Guilherme Cardassi', destino: 'ALM'));
    expect(find.text('Ajuste de inventário registrado'), findsOneWidget);
    expect(find.text('AJ-0001'), findsOneWidget);
    // a quantidade não repete o nome do material (ele já está na linha "Material")
    final container = ProviderScope.containerOf(tester.element(find.text('AJ-0001')));
    final nome = container.read(cadastrosProvider).item('23')!.descricao;
    expect(find.textContaining('· $nome'), findsNothing);
    expect(tester.takeException(), isNull);
    await tester.tap(find.text('Pronto'));
    await tester.pumpAndSettle();
    expect(find.text('AJ-0001'), findsNothing);
  });

  testWidgets('comprovante de saída fica no feminino', (tester) async {
    await abrirComprovante(tester, Movimento(id: 'SA-0001', tipo: TipoMovimento.saida, item: '23', quantidade: 2, quando: DateTime(2026, 11, 27, 15), quem: 'Guilherme Cardassi', origem: 'ALM'));
    expect(find.text('Saída registrada'), findsOneWidget);
  });
}
