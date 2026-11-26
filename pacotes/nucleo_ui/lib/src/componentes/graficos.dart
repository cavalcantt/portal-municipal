import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../tema/tokens.dart';

/// Barra de progresso fina e arredondada (0 a 1).
class BarraProgresso extends StatelessWidget {
  const BarraProgresso({super.key, required this.valor, this.cor = Cores.primaria, this.altura = 8});
  final double valor;
  final Color cor;
  final double altura;

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(altura),
    child: TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: valor.clamp(0, 1)),
      duration: const Duration(milliseconds: 650),
      curve: Curves.easeOutCubic,
      builder: (_, v, _) => LinearProgressIndicator(
        value: v,
        minHeight: altura,
        color: cor,
        backgroundColor: cor.withValues(alpha: .12),
      ),
    ),
  );
}

/// Item de um gráfico de barras.
@immutable
class ItemGrafico {
  const ItemGrafico(this.rotulo, this.valor, {this.texto, this.cor});
  final String rotulo;

  /// Valor de 0 a 1 (fração da barra cheia).
  final double valor;

  /// Texto à direita (ex.: "94,2%"). Sem ele, mostra a porcentagem.
  final String? texto;
  final Color? cor;
}

/// Barras horizontais com rótulo à esquerda e valor à direita.
/// [linhaMeta] desenha um traço de referência (ex.: frequência mínima de 75%).
class BarrasHorizontais extends StatelessWidget {
  const BarrasHorizontais({super.key, required this.itens, this.linhaMeta, this.corPadrao = Cores.primaria});
  final List<ItemGrafico> itens;
  final double? linhaMeta;
  final Color corPadrao;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Column(
      children: [
        for (final item in itens)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 7),
            child: Row(
              children: [
                SizedBox(
                  width: 180,
                  child: Text(item.rotulo, style: t.bodyMedium, maxLines: 1, overflow: TextOverflow.ellipsis),
                ),
                const SizedBox(width: Espaco.m),
                Expanded(
                  child: LayoutBuilder(
                    builder: (_, c) => Stack(
                      clipBehavior: Clip.none,
                      children: [
                        BarraProgresso(valor: item.valor, cor: item.cor ?? corPadrao, altura: 10),
                        if (linhaMeta != null)
                          Positioned(
                            left: c.maxWidth * linhaMeta!.clamp(0, 1) - 1,
                            top: -3,
                            bottom: -3,
                            child: Container(width: 2, color: Cores.texto.withValues(alpha: .45)),
                          ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: Espaco.m),
                SizedBox(
                  width: 58,
                  child: Text(
                    item.texto ?? '${(item.valor * 100).round()}%',
                    textAlign: TextAlign.right,
                    style: t.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

/// Fatia de uma rosca.
@immutable
class Fatia {
  const Fatia(this.rotulo, this.valor, this.cor);
  final String rotulo;
  final double valor;
  final Color cor;
}

/// Gráfico de rosca com legenda ao lado.
class Rosca extends StatelessWidget {
  const Rosca({super.key, required this.fatias, this.centro, this.tamanho = 150});
  final List<Fatia> fatias;
  final String? centro;
  final double tamanho;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final total = fatias.fold(0.0, (s, f) => s + f.valor);
    return Wrap(
      spacing: Espaco.gg,
      runSpacing: Espaco.g,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        SizedBox.square(
          dimension: tamanho,
          child: TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: 1),
            duration: const Duration(milliseconds: 800),
            curve: Curves.easeOutCubic,
            builder: (_, p, _) => CustomPaint(
              painter: _PintorRosca(fatias, total, p),
              child: Center(child: Text(centro ?? '', style: t.titleLarge, textAlign: TextAlign.center)),
            ),
          ),
        ),
        Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final f in fatias)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(width: 10, height: 10, decoration: BoxDecoration(color: f.cor, shape: BoxShape.circle)),
                    const SizedBox(width: Espaco.p),
                    Text(f.rotulo, style: t.bodyMedium),
                    const SizedBox(width: Espaco.p),
                    Text(
                      total == 0 ? '0%' : '${(f.valor / total * 100).round()}%',
                      style: t.bodyMedium?.copyWith(fontWeight: FontWeight.w700),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ],
    );
  }
}

class _PintorRosca extends CustomPainter {
  _PintorRosca(this.fatias, this.total, this.progresso);
  final List<Fatia> fatias;
  final double total;
  final double progresso;

  @override
  void paint(Canvas canvas, Size size) {
    const espessura = 18.0;
    final r = Rect.fromCircle(center: size.center(Offset.zero), radius: size.shortestSide / 2 - espessura / 2);
    final base = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = espessura
      ..color = Cores.borda;
    canvas.drawArc(r, 0, math.pi * 2, false, base);
    if (total <= 0) return;
    var inicio = -math.pi / 2;
    for (final f in fatias) {
      final varredura = f.valor / total * math.pi * 2 * progresso;
      canvas.drawArc(
        r,
        inicio,
        math.max(0, varredura - .04),
        false,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = espessura
          ..strokeCap = StrokeCap.round
          ..color = f.cor,
      );
      inicio += varredura;
    }
  }

  @override
  bool shouldRepaint(_PintorRosca old) => old.progresso != progresso || old.fatias != fatias;
}
