import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../tema/tokens.dart';

/// Barra de progresso fina e arredondada (0 a 1).
class BarraProgresso extends StatelessWidget {
  const BarraProgresso({super.key, required this.valor, this.cor, this.altura = 8});
  final double valor;
  final Color? cor;
  final double altura;

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(altura),
    child: TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: valor.clamp(0, 1)),
      duration: const Duration(milliseconds: 650),
      curve: Curves.easeOutCubic,
      builder: (_, v, _) => Container(
        height: altura,
        color: (cor ?? Theme.of(context).colorScheme.primary).withValues(alpha: .11),
        alignment: Alignment.centerLeft,
        child: FractionallySizedBox(
          widthFactor: v,
          child: Container(
            height: altura,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(altura),
              gradient: LinearGradient(
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
                colors: [Color.lerp(cor ?? Theme.of(context).colorScheme.primary, Colors.white, 0.22)!, cor ?? Theme.of(context).colorScheme.primary],
              ),
            ),
          ),
        ),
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
  const BarrasHorizontais({
    super.key,
    required this.itens,
    this.linhaMeta,
    this.corPadrao,
    this.larguraRotulo = 130,
  });
  final List<ItemGrafico> itens;
  final double? linhaMeta;
  final Color? corPadrao;
  final double larguraRotulo;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (final item in itens)
          _LinhaBarraHorizontal(item: item, linhaMeta: linhaMeta, corPadrao: corPadrao ?? Theme.of(context).colorScheme.primary, larguraRotulo: larguraRotulo),
      ],
    );
  }
}

class _LinhaBarraHorizontal extends StatefulWidget {
  const _LinhaBarraHorizontal({
    required this.item,
    required this.linhaMeta,
    required this.corPadrao,
    required this.larguraRotulo,
  });

  final ItemGrafico item;
  final double? linhaMeta;
  final Color? corPadrao;
  final double larguraRotulo;

  @override
  State<_LinhaBarraHorizontal> createState() => _LinhaBarraHorizontalState();
}

class _LinhaBarraHorizontalState extends State<_LinhaBarraHorizontal> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final cor = widget.item.cor ?? widget.corPadrao;
    return MouseRegion(
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() => _hover = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 140),
        padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 6),
        decoration: BoxDecoration(
          color: _hover ? Theme.of(context).colorScheme.primary.withValues(alpha: 0.08) : Colors.transparent,
          borderRadius: BorderRadius.circular(Raio.p),
        ),
        child: Row(
          children: [
            SizedBox(
              width: widget.larguraRotulo,
              child: Text(widget.item.rotulo, style: t.bodyMedium?.copyWith(fontWeight: _hover ? FontWeight.w600 : null)),
            ),
            const SizedBox(width: Espaco.m),
            Expanded(
              child: LayoutBuilder(
                builder: (_, c) => Stack(
                  clipBehavior: Clip.none,
                  children: [
                    BarraProgresso(valor: widget.item.valor, cor: cor, altura: 10),
                    if (widget.linhaMeta != null)
                      Positioned(
                        left: c.maxWidth * widget.linhaMeta!.clamp(0, 1) - 1.5,
                        top: -3,
                        bottom: -3,
                        child: Container(
                          width: 3,
                          decoration: BoxDecoration(
                            color: Cores.texto.withValues(alpha: _hover ? .75 : .45),
                            borderRadius: BorderRadius.circular(Raio.total),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: Espaco.m),
            SizedBox(
              width: 58,
              child: Text(
                widget.item.texto ?? '${(widget.item.valor * 100).round()}%',
                textAlign: TextAlign.right,
                style: t.bodyMedium?.copyWith(fontWeight: FontWeight.w700, fontFeatures: const [FontFeature.tabularFigures()]),
              ),
            ),
          ],
        ),
      ),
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

/// Dimensão ou competência avaliada em um gráfico de radar (raio / teia).
@immutable
class ItemRadar {
  const ItemRadar(this.rotulo, this.valor);
  final String rotulo;

  /// Valor de 0.0 a 1.0 (ou fração da meta).
  final double valor;
}

/// Gráfico de teia / radar para comparar múltiplas áreas de desenvolvimento pedagógico.
class GraficoRadar extends StatelessWidget {
  const GraficoRadar({
    super.key,
    required this.itens,
    this.tamanho = 230,
    this.cor,
  });

  final List<ItemRadar> itens;
  final double tamanho;
  final Color? cor;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return SizedBox.square(
      dimension: tamanho,
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: 1),
        duration: const Duration(milliseconds: 750),
        curve: Curves.easeOutCubic,
        builder: (_, p, _) => CustomPaint(
          painter: _PintorRadar(itens: itens, cor: cor ?? Theme.of(context).colorScheme.primary, progresso: p, textStyle: t.bodySmall ?? const TextStyle(fontSize: 10)),
        ),
      ),
    );
  }
}

class _PintorRadar extends CustomPainter {
  _PintorRadar({
    required this.itens,
    required this.cor,
    required this.progresso,
    required this.textStyle,
  });

  final List<ItemRadar> itens;
  final Color cor;
  final double progresso;
  final TextStyle textStyle;

  @override
  void paint(Canvas canvas, Size size) {
    if (itens.isEmpty) return;
    final center = size.center(Offset.zero);
    final radius = (math.min(size.width, size.height) / 2) - 24;
    final n = itens.length;

    // Teia concêntrica de referência (25%, 50%, 75%, 100%)
    for (int step = 1; step <= 4; step++) {
      final r = radius * (step / 4);
      final path = Path();
      for (int i = 0; i < n; i++) {
        final angle = -math.pi / 2 + (2 * math.pi * i / n);
        final p = Offset(center.dx + r * math.cos(angle), center.dy + r * math.sin(angle));
        if (i == 0) {
          path.moveTo(p.dx, p.dy);
        } else {
          path.lineTo(p.dx, p.dy);
        }
      }
      path.close();
      canvas.drawPath(
        path,
        Paint()
          ..style = PaintingStyle.stroke
          ..color = Cores.borda.withValues(alpha: step == 4 ? .8 : .4)
          ..strokeWidth = step == 4 ? 1.5 : 1,
      );
    }

    // Eixos radiais
    for (int i = 0; i < n; i++) {
      final angle = -math.pi / 2 + (2 * math.pi * i / n);
      final p = Offset(center.dx + radius * math.cos(angle), center.dy + radius * math.sin(angle));
      canvas.drawLine(
        center,
        p,
        Paint()
          ..color = Cores.borda.withValues(alpha: .5)
          ..strokeWidth = 1,
      );

      // Rótulos externos
      final labelDist = radius + 14;
      final labelPos = Offset(center.dx + labelDist * math.cos(angle), center.dy + labelDist * math.sin(angle));
      final tp = TextPainter(
        text: TextSpan(text: itens[i].rotulo, style: textStyle.copyWith(fontWeight: FontWeight.w600, color: Cores.texto)),
        textDirection: TextDirection.ltr,
      )..layout();
      final offset = Offset(labelPos.dx - tp.width / 2, labelPos.dy - tp.height / 2);
      tp.paint(canvas, offset);
    }

    // Polígono de dados do aluno
    final dataPath = Path();
    final points = <Offset>[];
    for (int i = 0; i < n; i++) {
      final angle = -math.pi / 2 + (2 * math.pi * i / n);
      final val = itens[i].valor.clamp(0.0, 1.0) * progresso;
      final r = radius * val;
      final p = Offset(center.dx + r * math.cos(angle), center.dy + r * math.sin(angle));
      points.add(p);
      if (i == 0) {
        dataPath.moveTo(p.dx, p.dy);
      } else {
        dataPath.lineTo(p.dx, p.dy);
      }
    }
    dataPath.close();

    // Preenchimento suave e borda
    canvas.drawPath(
      dataPath,
      Paint()
        ..style = PaintingStyle.fill
        ..color = cor.withValues(alpha: .25),
    );
    canvas.drawPath(
      dataPath,
      Paint()
        ..style = PaintingStyle.stroke
        ..color = cor
        ..strokeWidth = 2.5
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );

    // Vértices com marcadores circulares
    for (final p in points) {
      canvas.drawCircle(p, 4.5, Paint()..color = cor);
      canvas.drawCircle(p, 2.5, Paint()..color = Colors.white);
    }
  }

  @override
  bool shouldRepaint(_PintorRadar old) => old.progresso != progresso || old.itens != itens || old.cor != cor;
}
