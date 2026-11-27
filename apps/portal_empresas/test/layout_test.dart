import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// No topo da tela só o título e o "Como funciona": os botões de ação ficam
/// perto da lista (BarraAcoesLista, VisaoDados.acoes ou Secao.acao).
void main() {
  test('telas do estoque, compras, financeiro e cadastros sem botões no topo', () {
    final raiz = Directory.current.parent.parent;
    final erros = <String>[];
    for (final pasta in ['modulos/estoque/lib/src/telas', 'modulos/compras/lib/src/telas', 'modulos/financeiro/lib/src/telas', 'modulos/identificacao/lib/src/telas', 'pacotes/cadastros/lib/src/telas']) {
      for (final f in Directory('${raiz.path}/$pasta').listSync().whereType<File>().where((f) => f.path.endsWith('.dart'))) {
        final s = f.readAsStringSync();
        if (!s.contains('TelaPadrao(')) continue;
        // o painel tem só "Ver gráficos" no topo: troca a visualização, não muda dados
        if (f.uri.pathSegments.last == 'painel_tela.dart') continue;
        if (RegExp(r'TelaPadrao\([^;]*?\n      acoes: \[', dotAll: true).hasMatch(s)) erros.add(f.uri.pathSegments.last);
      }
    }
    expect(erros, isEmpty, reason: 'mova os botões para perto da lista');
  });
}
