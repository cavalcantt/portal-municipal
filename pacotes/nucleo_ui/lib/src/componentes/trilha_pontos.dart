import 'package:flutter/material.dart';

import '../tema/tokens.dart';

/// Trilha de rastreio numa linha só (como a de entregas): um ponto por etapa,
/// todos visíveis de uma vez, ligados por pontilhado. A etapa atual vira um
/// ícone ([iconeAtual]) com o nome dela em cima. Cabe em qualquer largura.
class TrilhaPontos extends StatelessWidget {
  const TrilhaPontos({super.key, required this.etapas, required this.atual, this.concluida = false, this.iconeAtual = Icons.inventory_2_rounded, this.cor});

  final List<String> etapas;

  /// Índice da etapa atual.
  final int atual;

  /// Todas feitas (a última etapa também fica marcada).
  final bool concluida;
  final IconData iconeAtual;
  final Color? cor;

  @override
  Widget build(BuildContext context) {
    final c = cor ?? Theme.of(context).colorScheme.primary;
    final t = Theme.of(context).textTheme;
    bool feita(int i) => concluida || i < atual;
    Widget ponto(int i) {
      if (!concluida && i == atual) {
        return Container(
          width: 26,
          height: 26,
          decoration: BoxDecoration(color: c.withValues(alpha: .12), shape: BoxShape.circle),
          child: Icon(iconeAtual, size: 15, color: c),
        );
      }
      return Container(
        width: 14,
        height: 14,
        decoration: BoxDecoration(
          color: feita(i) ? c : Cores.superficie,
          shape: BoxShape.circle,
          border: Border.all(color: feita(i) ? c : Cores.bordaForte, width: 2),
        ),
        child: feita(i) ? const Icon(Icons.check_rounded, size: 9, color: Colors.white) : null,
      );
    }

    final rotulo = concluida ? etapas.last : etapas[atual];
    final posicao = etapas.length < 2 ? 0.0 : (concluida ? etapas.length - 1 : atual) / (etapas.length - 1);
    return Semantics(
      label: 'Etapa ${concluida ? etapas.length : atual + 1} de ${etapas.length}: $rotulo',
      child: ExcludeSemantics(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // nome da etapa atual, em cima do ponto dela
            Align(
              alignment: Alignment(posicao * 2 - 1, 0),
              child: Text(rotulo, style: t.bodySmall?.copyWith(fontSize: 11.5, fontWeight: FontWeight.w700, color: c)),
            ),
            const SizedBox(height: Espaco.xs),
            SizedBox(
              height: 26,
              child: Row(
                children: [
                  for (var i = 0; i < etapas.length; i++) ...[
                    if (i > 0) Expanded(child: _Pontilhado(cor: feita(i) || (!concluida && i == atual) ? c : Cores.bordaForte)),
                    ponto(i),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Pontilhado extends StatelessWidget {
  const _Pontilhado({required this.cor});
  final Color cor;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (_, c) {
      final n = (c.maxWidth / 7).floor().clamp(1, 200);
      return Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          for (var i = 0; i < n; i++)
            Container(
              width: 3,
              height: 3,
              decoration: BoxDecoration(color: cor, shape: BoxShape.circle),
            ),
        ],
      );
    },
  );
}
