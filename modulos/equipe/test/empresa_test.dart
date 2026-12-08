import 'package:equipe/equipe.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nucleo/nucleo.dart';

const _fabrica = Organizacao(nome: 'Cardassi', uf: 'SP', cidade: 'Araçatuba', tipo: TipoOrganizacao.empresa, modulosContratados: {ModuloId.equipe});

void main() {
  test('CNPJ confere os dígitos verificadores', () {
    expect(EmpresaTela.cnpjValido(''), isTrue);
    expect(EmpresaTela.cnpjValido('11.222.333/0001-81'), isTrue);
    expect(EmpresaTela.cnpjValido('11.222.333/0001-82'), isFalse);
    expect(EmpresaTela.cnpjValido('11111111111111'), isFalse);
  });

  testWidgets('salvar os dados troca a empresa em todo o sistema', (tester) async {
    tester.view.physicalSize = const Size(1400, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final c = ProviderContainer(overrides: [organizacaoProvider.overrideWith((ref) => ref.watch(empresaEditadaProvider) ?? _fabrica)]);
    addTearDown(c.dispose);
    await tester.pumpWidget(UncontrolledProviderScope(
      container: c,
      child: const MediaQuery(data: MediaQueryData(disableAnimations: true, size: Size(1400, 1000)), child: MaterialApp(home: Scaffold(body: EmpresaTela()))),
    ));
    await tester.pump();
    await tester.enterText(find.widgetWithText(TextField, 'Razão social'), 'Cardassi Assistência Familiar Ltda');
    await tester.enterText(find.widgetWithText(TextField, 'CNPJ'), '11.222.333/0001-81');
    await tester.pump();
    await tester.tap(find.text('Salvar'));
    await tester.pump();
    final org = c.read(organizacaoProvider);
    expect(org.razaoSocial, 'Cardassi Assistência Familiar Ltda');
    expect(org.cnpj, '11.222.333/0001-81');
    expect(org.nome, 'Cardassi');
    expect(org.contratou(ModuloId.equipe), isTrue);
  });
}
