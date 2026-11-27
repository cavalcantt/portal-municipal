import 'package:flutter/material.dart';

import '../tema/tokens.dart';

/// Blocos lado a lado no largo e um embaixo do outro no estreito. Diferente
/// da `Grade`, cada bloco tem a sua altura (serve para gráfico ao lado de lista).
class ColunasResponsivas extends StatelessWidget {
  const ColunasResponsivas({super.key, required this.filhos, this.flex, this.quebra = 920});

  final List<Widget> filhos;

  /// Peso de cada coluna (ex.: [3, 2]). Nulo = todas iguais.
  final List<int>? flex;
  final double quebra;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, c) {
      if (c.maxWidth < quebra) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final (i, f) in filhos.indexed) ...[if (i > 0) const SizedBox(height: Espaco.m + 2), f],
          ],
        );
      }
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final (i, f) in filhos.indexed) ...[if (i > 0) const SizedBox(width: Espaco.g), Expanded(flex: flex != null && i < flex!.length ? flex![i] : 1, child: f)],
        ],
      );
    },
  );
}
