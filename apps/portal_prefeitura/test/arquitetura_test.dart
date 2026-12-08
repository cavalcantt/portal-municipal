import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Regras da estrutura. Se um teste daqui quebrar, a correção é no código,
/// não no teste: elas mantêm a plataforma fácil de manter.
void main() {
  final raiz = Directory.current.parent.parent; // apps/portal_prefeitura -> raiz
  final modulos = Directory('${raiz.path}/modulos').listSync().whereType<Directory>().toList();
  final nomes = modulos.map((d) => d.uri.pathSegments.where((s) => s.isNotEmpty).last).toSet();

  Iterable<File> dartsDe(Directory d) =>
      d.listSync(recursive: true).whereType<File>().where((f) => f.path.endsWith('.dart'));

  test('um módulo nunca importa outro módulo (só o núcleo)', () {
    final erros = <String>[];
    for (final m in modulos) {
      final nome = m.uri.pathSegments.where((s) => s.isNotEmpty).last;
      for (final f in dartsDe(Directory('${m.path}/lib'))) {
        for (final outro in nomes.difference({nome})) {
          if (f.readAsStringSync().contains("package:$outro/")) erros.add('${f.path} importa $outro');
        }
      }
    }
    expect(erros, isEmpty);
  });

  test('o núcleo não conhece nenhum módulo', () {
    final erros = <String>[];
    for (final pacote in ['nucleo', 'nucleo_ui', 'cadastros']) {
      for (final f in dartsDe(Directory('${raiz.path}/pacotes/$pacote/lib'))) {
        for (final m in nomes) {
          if (f.readAsStringSync().contains("package:$m/")) erros.add('${f.path} importa $m');
        }
      }
    }
    expect(erros, isEmpty);
  });

  test('toda tela de módulo tem o passo a passo "Como funciona"', () {
    final semAjuda = <String>[];
    for (final m in modulos) {
      for (final f in dartsDe(Directory('${m.path}/lib/src/telas'))) {
        final s = f.readAsStringSync();
        if (s.contains('TelaPadrao(') && !s.contains('PassoAjuda(')) semAjuda.add(f.path);
      }
    }
    expect(semAjuda, isEmpty);
  });

  test('padrões de layout: texto inteiro, modal padrão, sem borda colorida', () {
    final erros = <String>[];
    for (final pasta in ['${raiz.path}/modulos', '${raiz.path}/apps/portal_prefeitura/lib', '${raiz.path}/apps/portal_empresas/lib', '${raiz.path}/pacotes/nucleo_ui/lib']) {
      for (final f in dartsDe(Directory(pasta))) {
        final s = f.readAsStringSync();
        final nome = f.uri.pathSegments.last;
        if (s.contains('TextOverflow.ellipsis')) erros.add('$nome corta texto com "..." (use texto inteiro)');
        if (s.contains('Border(left:')) erros.add('$nome usa faixa colorida (use Pulso para alerta)');
        if (s.contains('SegmentedButton')) {
          erros.add('$nome usa SegmentedButton plano (use SeletorCapsulaFluida ou BarraFiltros)');
        }
        if (RegExp(r'\bTabBar\s*\(').hasMatch(s)) {
          erros.add('$nome usa TabBar padrão do Material (use SeletorCapsulaFluida ou AbasPastaFichario)');
        }
        // modal só pela mostrarModal / mostrarCadastroEmPassos (o núcleo_ui é quem as define)
        if (!f.path.contains('nucleo_ui') && RegExp(r'showDialog<|showDialog\(').hasMatch(s)) {
          erros.add('$nome abre modal fora do padrão (use mostrarModal)');
        }
        // na web não se usa painel de baixo: é sempre a modal padrão
        if (s.contains('showModalBottomSheet') || s.contains('DraggableScrollableSheet')) {
          erros.add('$nome usa painel de baixo (use mostrarModal)');
        }
      }
    }
    expect(erros, isEmpty);
  });

  test('nenhum arquivo passa de 450 linhas (dividir por assunto)', () {
    final grandes = <String>[];
    for (final pasta in ['pacotes', 'modulos', 'apps']) {
      for (final f in dartsDe(Directory('${raiz.path}/$pasta'))) {
        if (f.path.contains('${Platform.pathSeparator}build${Platform.pathSeparator}')) continue;
        final n = f.readAsLinesSync().length;
        if (n > 450) grandes.add('${f.path} ($n linhas)');
      }
    }
    expect(grandes, isEmpty);
  });
}
