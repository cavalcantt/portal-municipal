import 'package:flutter/material.dart';

import '../tema/tokens.dart';

/// Coluna de uma [TabelaDados].
@immutable
class ColunaTabela<T> {
  const ColunaTabela(this.titulo, this.celula, {this.flex = 1, this.alinharDireita = false});
  final String titulo;
  final Widget Function(T linha) celula;
  final int flex;
  final bool alinharDireita;
}

/// Tabela clean: cabeçalho discreto, linhas com divisória e toque na linha.
/// No celular, cada linha vira um cartão com "título: valor".
class TabelaDados<T> extends StatelessWidget {
  const TabelaDados({super.key, required this.colunas, required this.linhas, this.aoTocar, this.vazio});
  final List<ColunaTabela<T>> colunas;
  final List<T> linhas;
  final void Function(T linha)? aoTocar;
  final Widget? vazio;

  @override
  Widget build(BuildContext context) {
    if (linhas.isEmpty && vazio != null) return vazio!;
    return LayoutBuilder(
      builder: (context, c) => c.maxWidth < 640 ? _empilhada(context) : _larga(context),
    );
  }

  Widget _larga(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final cabecalho = t.bodySmall?.copyWith(fontWeight: FontWeight.w700, letterSpacing: .3);
    Widget linhaDe(List<Widget> celulas, {VoidCallback? toque}) => InkWell(
      onTap: toque,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 4),
        child: Row(
          children: [
            for (final (i, col) in colunas.indexed)
              Expanded(
                flex: col.flex,
                child: Align(
                  alignment: col.alinharDireita ? Alignment.centerRight : Alignment.centerLeft,
                  child: celulas[i],
                ),
              ),
          ],
        ),
      ),
    );
    return Column(
      children: [
        linhaDe([for (final col in colunas) Text(col.titulo.toUpperCase(), style: cabecalho)]),
        const Divider(),
        for (final l in linhas) ...[
          linhaDe([for (final col in colunas) col.celula(l)], toque: aoTocar == null ? null : () => aoTocar!(l)),
          const Divider(),
        ],
      ],
    );
  }

  Widget _empilhada(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Column(
      children: [
        for (final l in linhas)
          Padding(
            padding: const EdgeInsets.only(bottom: Espaco.p),
            child: Material(
              color: Cores.fundo,
              borderRadius: BorderRadius.circular(Raio.m),
              child: InkWell(
                borderRadius: BorderRadius.circular(Raio.m),
                onTap: aoTocar == null ? null : () => aoTocar!(l),
                child: Padding(
                  padding: const EdgeInsets.all(Espaco.m),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      colunas.first.celula(l),
                      for (final col in colunas.skip(1))
                        Padding(
                          padding: const EdgeInsets.only(top: 6),
                          child: Row(
                            children: [
                              Text('${col.titulo}: ', style: t.bodySmall),
                              Flexible(child: col.celula(l)),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
