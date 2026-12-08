import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../tema/tokens.dart';

/// Um ponto do gráfico de colunas: duas séries (ex.: entradas e saídas) e,
/// opcionalmente, um valor de linha (ex.: saldo).
@immutable
class PontoColunas {
  const PontoColunas(this.rotulo, this.a, this.b, {this.linha});
  final String rotulo;
  final double a;
  final double b;
  final double? linha;
}

/// Colunas lado a lado por período (duas séries) com uma linha por cima.
/// As colunas crescem ao abrir; passar o mouse mostra os valores do dia.
class GraficoColunasLinha extends StatefulWidget {
  const GraficoColunasLinha({super.key, required this.pontos, required this.rotuloA, required this.rotuloB, this.rotuloLinha, this.corA, this.corB = Cores.alerta, this.formatar, this.altura = 220});

  final List<PontoColunas> pontos;
  final String rotuloA;
  final String rotuloB;
  final String? rotuloLinha;
  final Color? corA;
  final Color corB;
  final String Function(double)? formatar;
  final double altura;

  @override
  State<GraficoColunasLinha> createState() => _GraficoColunasLinhaState();
}

class _GraficoColunasLinhaState extends State<GraficoColunasLinha> {
  int? _foco;

  String _f(double v) => widget.formatar?.call(v) ?? v.toStringAsFixed(0);

  @override
  Widget build(BuildContext context) {
    final corA = widget.corA ?? Theme.of(context).colorScheme.primary;
    final t = Theme.of(context).textTheme;
    final semAnim = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          spacing: Espaco.g,
          runSpacing: Espaco.p,
          children: [
            _Legenda(cor: corA, texto: widget.rotuloA),
            _Legenda(cor: widget.corB, texto: widget.rotuloB),
            if (widget.rotuloLinha != null) _Legenda(cor: Cores.texto, texto: widget.rotuloLinha!, linha: true),
          ],
        ),
        const SizedBox(height: Espaco.m),
        SizedBox(
          height: widget.altura,
          child: LayoutBuilder(
            builder: (context, c) {
              final n = widget.pontos.length;
              final largura = c.maxWidth / math.max(n, 1);
              return MouseRegion(
                onHover: (e) => setState(() => _foco = (e.localPosition.dx / largura).floor().clamp(0, n - 1)),
                onExit: (_) => setState(() => _foco = null),
                child: GestureDetector(
                  onTapDown: (e) => setState(() => _foco = (e.localPosition.dx / largura).floor().clamp(0, n - 1)),
                  child: TweenAnimationBuilder<double>(
                    tween: Tween(begin: semAnim ? 1 : 0, end: 1),
                    duration: const Duration(milliseconds: 750),
                    curve: Curves.easeOutCubic,
                    builder: (context, p, _) => Stack(
                      clipBehavior: Clip.none,
                      children: [
                        Positioned.fill(child: CustomPaint(painter: _Pintor(widget.pontos, corA, widget.corB, p, _foco))),
                        if (_foco != null) _dica(context, _foco!, largura, c.maxWidth, corA),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: Espaco.p),
        Row(
          children: [
            for (final (i, pt) in widget.pontos.indexed)
              Expanded(
                child: Text(
                  widget.pontos.length > 10 && i.isOdd ? '' : pt.rotulo,
                  textAlign: TextAlign.center,
                  style: t.bodySmall?.copyWith(fontSize: 11, color: i == _foco ? Cores.texto : Cores.textoFraco),
                ),
              ),
          ],
        ),
      ],
    );
  }

  Widget _dica(BuildContext context, int i, double largura, double total, Color corA) {
    final pt = widget.pontos[i];
    const w = 170.0;
    final double x = (i * largura + largura / 2 - w / 2).clamp(0.0, math.max(0.0, total - w)).toDouble();
    final t = Theme.of(context).textTheme;
    return Positioned(
      left: x,
      top: 0,
      child: IgnorePointer(
        child: Container(
          width: w,
          padding: const EdgeInsets.all(Espaco.m),
          decoration: BoxDecoration(color: Cores.superficie, borderRadius: BorderRadius.circular(Raio.m), boxShadow: Sombras.media),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(pt.rotulo, style: t.bodySmall?.copyWith(fontWeight: FontWeight.w700)),
              const SizedBox(height: 4),
              _Legenda(cor: corA, texto: '${widget.rotuloA}: ${_f(pt.a)}'),
              _Legenda(cor: widget.corB, texto: '${widget.rotuloB}: ${_f(pt.b)}'),
              if (pt.linha != null && widget.rotuloLinha != null) _Legenda(cor: Cores.texto, texto: '${widget.rotuloLinha}: ${_f(pt.linha!)}', linha: true),
            ],
          ),
        ),
      ),
    );
  }
}

class _Legenda extends StatelessWidget {
  const _Legenda({required this.cor, required this.texto, this.linha = false});
  final Color cor;
  final String texto;
  final bool linha;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Container(
        width: linha ? 14 : 10,
        height: linha ? 3 : 10,
        decoration: BoxDecoration(color: cor, borderRadius: BorderRadius.circular(3)),
      ),
      const SizedBox(width: 6),
      Flexible(child: Text(texto, style: Theme.of(context).textTheme.bodySmall)),
    ],
  );
}

class _Pintor extends CustomPainter {
  _Pintor(this.pontos, this.corA, this.corB, this.progresso, this.foco);
  final List<PontoColunas> pontos;
  final Color corA;
  final Color corB;
  final double progresso;
  final int? foco;

  @override
  void paint(Canvas canvas, Size size) {
    if (pontos.isEmpty) return;
    final maxBar = pontos.fold<double>(1, (m, p) => math.max(m, math.max(p.a, p.b)));
    final linhas = [for (final p in pontos) ?p.linha];
    final maxLinha = linhas.isEmpty ? 1.0 : linhas.reduce(math.max);
    final minLinha = linhas.isEmpty ? 0.0 : linhas.reduce(math.min);
    final w = size.width / pontos.length;
    final topo = 36.0;
    final h = size.height - topo;

    final grade = Paint()
      ..color = Cores.borda
      ..strokeWidth = 1;
    for (var k = 0; k <= 3; k++) {
      final y = topo + h * k / 3;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), grade);
    }

    final barra = math.min(14.0, w * .28);
    for (final (i, p) in pontos.indexed) {
      final cx = i * w + w / 2;
      final apagado = foco != null && foco != i;
      if (foco == i) {
        canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(i * w + 2, topo - 8, w - 4, h + 8), const Radius.circular(10)), Paint()..color = corA.withValues(alpha: .06));
      }
      for (final (j, v, cor) in [(0, p.a, corA), (1, p.b, corB)]) {
        final alt = h * (v / maxBar) * progresso;
        final x = cx + (j == 0 ? -barra - 2 : 2);
        final r = RRect.fromRectAndCorners(Rect.fromLTWH(x, topo + h - alt, barra, alt), topLeft: const Radius.circular(5), topRight: const Radius.circular(5));
        canvas.drawRRect(r, Paint()..color = cor.withValues(alpha: apagado ? .35 : 1));
      }
    }

    if (linhas.length == pontos.length && linhas.length > 1) {
      final faixa = (maxLinha - minLinha).abs() < 1e-9 ? 1.0 : maxLinha - minLinha;
      final path = Path();
      final pts = <Offset>[];
      for (final (i, p) in pontos.indexed) {
        final y = topo + h * .12 + (h * .5) * (1 - (p.linha! - minLinha) / faixa);
        pts.add(Offset(i * w + w / 2, y));
      }
      final visiveis = (pts.length * progresso).ceil().clamp(1, pts.length);
      path.moveTo(pts.first.dx, pts.first.dy);
      for (var i = 1; i < visiveis; i++) {
        final a = pts[i - 1];
        final b = pts[i];
        final mx = (a.dx + b.dx) / 2;
        path.cubicTo(mx, a.dy, mx, b.dy, b.dx, b.dy);
      }
      canvas.drawPath(
        path,
        Paint()
          ..color = Cores.texto.withValues(alpha: .75)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2,
      );
      for (var i = 0; i < visiveis; i++) {
        canvas.drawCircle(pts[i], i == foco ? 5 : 3, Paint()..color = Cores.superficie);
        canvas.drawCircle(
          pts[i],
          i == foco ? 5 : 3,
          Paint()
            ..color = Cores.texto
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.6,
        );
      }
    }
  }

  @override
  bool shouldRepaint(_Pintor old) => old.progresso != progresso || old.foco != foco || old.pontos != pontos;
}
