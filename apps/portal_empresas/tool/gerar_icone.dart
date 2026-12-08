// Gerador dos ícones do app: renderiza o Caixa3D da casa num PNG, para o
// ícone instalado no celular ser o mesmo desenho que aparece nas telas.
//
// Não é um teste: mora fora de test/ justamente para não rodar na suíte e
// reescrever os PNGs a cada vez. Para regerar, de dentro de
// apps/portal_empresas:
//
//     flutter test tool/gerar_icone.dart
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nucleo_ui/nucleo_ui.dart';

const marinho = Color(0xFF002B6D);
const claro = Color(0xFFF6F8FC);

void main() {
  Future<void> gerar(WidgetTester tester, {required String arquivo, required int lado, required bool mascaravel, required bool fundoClaro}) async {
    final chave = GlobalKey();
    final fundo = fundoClaro ? claro : marinho;
    await tester.pumpWidget(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        home: Center(
          child: RepaintBoundary(
            key: chave,
            child: Container(
              width: lado.toDouble(),
              height: lado.toDouble(),
              decoration: BoxDecoration(
                color: fundo,
                // o mascarável é recortado pelo sistema: fundo quadrado inteiro
                borderRadius: mascaravel ? null : BorderRadius.circular(lado * 0.22),
              ),
              child: Center(
                // no mascarável o desenho encolhe para caber na área segura
                child: Caixa3D(forma: FormaCaixa3D.pilha, tamanho: lado * (mascaravel ? 0.52 : 0.68)),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final limite = chave.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    late Uint8List bytes;
    await tester.runAsync(() async {
      final imagem = await limite.toImage(pixelRatio: 2);
      final dados = await imagem.toByteData(format: ui.ImageByteFormat.png);
      bytes = dados!.buffer.asUint8List();
      imagem.dispose();
    });
    // o toImage sai no dobro do tamanho (pixelRatio 2): guarda assim mesmo,
    // o navegador e o Android reduzem melhor do que a gente
    File(arquivo).writeAsBytesSync(bytes);
  }

  testWidgets('gera os ícones do app a partir do Caixa3D', (tester) async {
    tester.view.physicalSize = const Size(1400, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    for (final (lado, claro) in [(256, false), (96, false)]) {
      await gerar(tester, arquivo: 'web/icons/Icon-${lado * 2}.png', lado: lado, mascaravel: false, fundoClaro: claro);
      await gerar(tester, arquivo: 'web/icons/Icon-maskable-${lado * 2}.png', lado: lado, mascaravel: true, fundoClaro: claro);
    }
    await gerar(tester, arquivo: 'web/favicon.png', lado: 32, mascaravel: false, fundoClaro: false);
    // fundoClaro: true troca o marinho pelo fundo claro do app, se um dia a
    // marca pedir o ícone do outro jeito

    expect(File('web/icons/Icon-512.png').existsSync(), isTrue);
  });
}
