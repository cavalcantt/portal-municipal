import 'package:flutter/material.dart';

import '../tema/tokens.dart';

/// Painel para conversas e listas que rolam por dentro (ex.: o assistente do
/// estoque): no celular sobe de baixo e ocupa [alturaCelular] da tela, com os
/// cantos de cima arredondados; no computador abre no meio, até 560 x 680.
///
/// É um pop-up da plataforma (não o painel de baixo do Material, proibido na
/// web): o conteúdo cuida da própria rolagem e o teclado empurra o painel.
Future<T?> mostrarPainel<T>(BuildContext context, {required WidgetBuilder construir, double alturaCelular = .88, String rotulo = 'Painel'}) {
  return showGeneralDialog<T>(
    context: context,
    barrierDismissible: true,
    barrierLabel: 'Fechar',
    barrierColor: const Color(0x661B1F36),
    transitionDuration: const Duration(milliseconds: 280),
    pageBuilder: (ctx, _, _) => _Painel(construir: construir, alturaCelular: alturaCelular, rotulo: rotulo),
    transitionBuilder: (ctx, a, _, filho) {
      final c = CurvedAnimation(parent: a, curve: Curves.easeOutCubic, reverseCurve: Curves.easeInCubic);
      final celular = MediaQuery.sizeOf(ctx).width < Quebra.celular;
      return FadeTransition(
        opacity: c,
        child: SlideTransition(position: Tween(begin: Offset(0, celular ? .25 : .04), end: Offset.zero).animate(c), child: filho),
      );
    },
  );
}

class _Painel extends StatelessWidget {
  const _Painel({required this.construir, required this.alturaCelular, required this.rotulo});
  final WidgetBuilder construir;
  final double alturaCelular;
  final String rotulo;

  @override
  Widget build(BuildContext context) {
    final mq = MediaQuery.of(context);
    final celular = mq.size.width < Quebra.celular;
    final conteudo = Material(
      color: Cores.superficie,
      clipBehavior: Clip.antiAlias,
      borderRadius: celular ? const BorderRadius.vertical(top: Radius.circular(28)) : BorderRadius.circular(Raio.xg),
      child: Semantics(scopesRoute: true, namesRoute: true, explicitChildNodes: true, label: rotulo, child: Builder(builder: construir)),
    );
    if (celular) {
      return Padding(
        padding: EdgeInsets.only(bottom: mq.viewInsets.bottom),
        child: Align(
          alignment: Alignment.bottomCenter,
          child: SizedBox(width: mq.size.width, height: (mq.size.height - mq.viewInsets.bottom) * alturaCelular, child: conteudo),
        ),
      );
    }
    return Center(
      child: Padding(
        padding: EdgeInsets.fromLTRB(Espaco.xg, Espaco.xg, Espaco.xg, Espaco.xg + mq.viewInsets.bottom),
        child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 560, maxHeight: 680), child: conteudo),
      ),
    );
  }
}
