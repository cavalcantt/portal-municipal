import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Formas da ilustração [Caixa3D].
enum FormaCaixa3D {
  /// Uma caixa de papelão com fita e etiqueta.
  caixa,

  /// Três caixas empilhadas.
  pilha,

  /// Caixas em cima de um palete.
  palete,

  /// Fileira de caixas sobre uma esteira (separação rápida).
  esteira,
}

/// Ícone de caixa em 3D (isométrico), no estilo suave da plataforma: luz de
/// cima, três tons por face, fita e etiqueta. É desenhado em tela (sem
/// imagem), então fica nítido em qualquer tamanho e aceita a cor da marca.
///
/// Sem [cor] é papelão; com [cor] as caixas ficam na cor (ex.: azul da marca
/// no mapa do estoque).
class Caixa3D extends StatelessWidget {
  const Caixa3D({super.key, this.forma = FormaCaixa3D.caixa, this.tamanho = 56, this.cor, this.sombra = true});

  final FormaCaixa3D forma;
  final double tamanho;
  final Color? cor;
  final bool sombra;

  /// Tom do papelão.
  static const papelao = Color(0xFFE0A866);

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: CustomPaint(
      size: Size.square(tamanho),
      painter: _PintorCaixas(forma: forma, cor: cor ?? papelao, papelao: cor == null, sombra: sombra),
    ),
  );
}

/// Um bloco no espaço: origem (x, y, z) e medidas (largura, fundo, altura).
typedef _Bloco = ({double x, double y, double z, double l, double f, double a, _Tipo tipo});

enum _Tipo { caixa, palete, esteira }

class _PintorCaixas extends CustomPainter {
  const _PintorCaixas({required this.forma, required this.cor, required this.papelao, required this.sombra});
  final FormaCaixa3D forma;
  final Color cor;
  final bool papelao;
  final bool sombra;

  static final _c30 = math.cos(math.pi / 6);
  static const _s30 = .5;

  List<_Bloco> get _blocos => switch (forma) {
    FormaCaixa3D.caixa => [(x: 0, y: 0, z: 0, l: 1, f: .82, a: .78, tipo: _Tipo.caixa)],
    FormaCaixa3D.pilha => [
      (x: 0, y: 0, z: 0, l: 1, f: .8, a: .62, tipo: _Tipo.caixa),
      (x: 1.06, y: .05, z: 0, l: .8, f: .75, a: .62, tipo: _Tipo.caixa),
      (x: .3, y: .02, z: .62, l: .9, f: .76, a: .58, tipo: _Tipo.caixa),
    ],
    FormaCaixa3D.palete => [
      (x: 0, y: 0, z: 0, l: 2, f: 1.6, a: .16, tipo: _Tipo.palete),
      (x: .06, y: .06, z: .16, l: .9, f: .72, a: .62, tipo: _Tipo.caixa),
      (x: 1.02, y: .06, z: .16, l: .9, f: .72, a: .62, tipo: _Tipo.caixa),
      (x: .06, y: .82, z: .16, l: .9, f: .72, a: .62, tipo: _Tipo.caixa),
      (x: 1.02, y: .82, z: .16, l: .9, f: .72, a: .62, tipo: _Tipo.caixa),
      (x: .5, y: .45, z: .78, l: .95, f: .75, a: .58, tipo: _Tipo.caixa),
    ],
    FormaCaixa3D.esteira => [
      (x: 0, y: 0, z: 0, l: 2.6, f: .9, a: .22, tipo: _Tipo.esteira),
      (x: .15, y: .1, z: .22, l: .7, f: .66, a: .5, tipo: _Tipo.caixa),
      (x: 1.0, y: .1, z: .22, l: .7, f: .66, a: .5, tipo: _Tipo.caixa),
      (x: 1.85, y: .1, z: .22, l: .62, f: .66, a: .46, tipo: _Tipo.caixa),
    ],
  };

  Offset _p(double x, double y, double z) => Offset((x - y) * _c30, (x + y) * _s30 - z);

  @override
  void paint(Canvas canvas, Size size) {
    final blocos = _blocos;
    // limites do desenho em coordenadas de projeção, para caber no quadrado
    var minX = double.infinity, minY = double.infinity, maxX = -double.infinity, maxY = -double.infinity;
    for (final b in blocos) {
      for (final (dx, dy, dz) in [(0.0, 0.0, 0.0), (1.0, 0.0, 0.0), (0.0, 1.0, 0.0), (1.0, 1.0, 0.0), (0.0, 0.0, 1.0), (1.0, 0.0, 1.0), (0.0, 1.0, 1.0), (1.0, 1.0, 1.0)]) {
        final q = _p(b.x + dx * b.l, b.y + dy * b.f, b.z + dz * b.a);
        minX = math.min(minX, q.dx);
        maxX = math.max(maxX, q.dx);
        minY = math.min(minY, q.dy);
        maxY = math.max(maxY, q.dy);
      }
    }
    final margem = size.width * .08;
    final escala = math.min((size.width - 2 * margem) / (maxX - minX), (size.height - 2 * margem - size.height * .06) / (maxY - minY));
    final desloc = Offset((size.width - (maxX - minX) * escala) / 2 - minX * escala, (size.height - (maxY - minY) * escala) / 2 - minY * escala - size.height * .03);
    Offset pt(double x, double y, double z) => _p(x, y, z) * escala + desloc;

    if (sombra) {
      final base = Rect.fromCenter(center: Offset(size.width / 2, desloc.dy + maxY * escala + size.height * .01), width: (maxX - minX) * escala * .92, height: size.height * .1);
      canvas.drawOval(
        base,
        Paint()
          ..color = const Color(0xFF1B1F36).withValues(alpha: .16)
          ..maskFilter = MaskFilter.blur(BlurStyle.normal, size.width * .04),
      );
    }

    // de trás para a frente: quem está mais perto do observador por último
    final ordem = [...blocos]..sort((a, b) => (a.x + a.y + a.z).compareTo(b.x + b.y + b.z));
    for (final b in ordem) {
      _bloco(canvas, b, pt, escala);
    }
  }

  void _bloco(Canvas canvas, _Bloco b, Offset Function(double, double, double) pt, double escala) {
    final x0 = b.x, y0 = b.y, z0 = b.z, x1 = b.x + b.l, y1 = b.y + b.f, z1 = b.z + b.a;
    final base = switch (b.tipo) {
      _Tipo.caixa => cor,
      _Tipo.palete => const Color(0xFFC9A27A),
      _Tipo.esteira => const Color(0xFF5E6380),
    };
    final topo = Color.lerp(base, Colors.white, .30)!;
    final esquerda = Color.lerp(base, Colors.white, .06)!;
    final direita = Color.lerp(base, Colors.black, .16)!;

    Path face(List<Offset> pts) => Path()..addPolygon(pts, true);
    final pTopo = face([pt(x0, y0, z1), pt(x1, y0, z1), pt(x1, y1, z1), pt(x0, y1, z1)]);
    // face da frente à esquerda (y = y1) e à direita (x = x1)
    final pEsq = face([pt(x0, y1, z1), pt(x1, y1, z1), pt(x1, y1, z0), pt(x0, y1, z0)]);
    final pDir = face([pt(x1, y0, z1), pt(x1, y1, z1), pt(x1, y1, z0), pt(x1, y0, z0)]);

    final r = Offset.zero & const Size(1, 1);
    canvas.drawPath(
      pEsq,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [esquerda, Color.lerp(esquerda, Colors.black, .05)!],
        ).createShader(pEsq.getBounds().isEmpty ? r : pEsq.getBounds()),
    );
    canvas.drawPath(
      pDir,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [direita, Color.lerp(direita, Colors.black, .08)!],
        ).createShader(pDir.getBounds().isEmpty ? r : pDir.getBounds()),
    );
    canvas.drawPath(pTopo, Paint()..color = topo);

    // arestas suaves (luz batendo na quina)
    final aresta = Paint()
      ..color = Colors.white.withValues(alpha: .55)
      ..strokeWidth = math.max(.8, escala * .012)
      ..style = PaintingStyle.stroke
      ..strokeJoin = StrokeJoin.round;
    canvas.drawLine(pt(x1, y1, z1), pt(x1, y1, z0), aresta);
    canvas.drawPath(face([pt(x0, y1, z1), pt(x1, y1, z1), pt(x1, y0, z1)])..close(), aresta..color = Colors.white.withValues(alpha: .35));

    switch (b.tipo) {
      case _Tipo.caixa:
        _fitaEEtiqueta(canvas, b, pt, escala);
      case _Tipo.palete:
        // vãos do palete na frente
        final vao = Paint()..color = Color.lerp(base, Colors.black, .45)!;
        for (final (a, c) in [(.18, .38), (.62, .82)]) {
          canvas.drawPath(face([pt(x0 + b.l * a, y1, z0 + b.a * .75), pt(x0 + b.l * c, y1, z0 + b.a * .75), pt(x0 + b.l * c, y1, z0), pt(x0 + b.l * a, y1, z0)]), vao);
          canvas.drawPath(face([pt(x1, y0 + b.f * a, z0 + b.a * .75), pt(x1, y0 + b.f * c, z0 + b.a * .75), pt(x1, y0 + b.f * c, z0), pt(x1, y0 + b.f * a, z0)]), vao);
        }
      case _Tipo.esteira:
        // roletes na lateral
        final rolete = Paint()..color = Colors.white.withValues(alpha: .5);
        for (var i = 1; i < 8; i++) {
          canvas.drawCircle(pt(x0 + b.l * i / 8, y1, z0 + b.a * .5), escala * .035, rolete);
        }
    }
  }

  void _fitaEEtiqueta(Canvas canvas, _Bloco b, Offset Function(double, double, double) pt, double escala) {
    final x0 = b.x, y0 = b.y, x1 = b.x + b.l, y1 = b.y + b.f, z0 = b.z, z1 = b.z + b.a;
    Path face(List<Offset> pts) => Path()..addPolygon(pts, true);
    final fita = papelao ? const Color(0xFFF3D9AE) : Colors.white.withValues(alpha: .38);
    final fitaLado = papelao ? const Color(0xFFD9B27E) : Colors.white.withValues(alpha: .22);
    final m = b.f * .11;
    final yc = y0 + b.f / 2;
    // fita no topo (de ponta a ponta) e descendo pela face da direita
    canvas.drawPath(face([pt(x0, yc - m, z1), pt(x1, yc - m, z1), pt(x1, yc + m, z1), pt(x0, yc + m, z1)]), Paint()..color = fita);
    canvas.drawPath(face([pt(x1, yc - m, z1), pt(x1, yc + m, z1), pt(x1, yc + m, z1 - b.a * .42), pt(x1, yc - m, z1 - b.a * .42)]), Paint()..color = fitaLado);
    // etiqueta branca com duas linhas na face da esquerda
    if (b.l < .5) return;
    final ex0 = x0 + b.l * .14, ex1 = x0 + b.l * .46, ez1 = z0 + b.a * .62, ez0 = z0 + b.a * .26;
    canvas.drawPath(face([pt(ex0, y1, ez1), pt(ex1, y1, ez1), pt(ex1, y1, ez0), pt(ex0, y1, ez0)]), Paint()..color = Colors.white.withValues(alpha: papelao ? .92 : .8));
    final linha = Paint()
      ..color = const Color(0xFF9195AD).withValues(alpha: .8)
      ..strokeWidth = math.max(.6, escala * .014);
    for (final f in [.75, .45]) {
      final z = ez0 + (ez1 - ez0) * f;
      canvas.drawLine(pt(ex0 + b.l * .04, y1, z), pt(ex1 - b.l * .04, y1, z), linha);
    }
  }

  @override
  bool shouldRepaint(_PintorCaixas old) => old.forma != forma || old.cor != cor || old.sombra != sombra;
}
