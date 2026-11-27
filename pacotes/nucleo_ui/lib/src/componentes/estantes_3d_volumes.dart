part of 'estantes_3d.dart';

extension on FormaVolume {
  /// Largura máxima de um volume (para um só não ocupar a prateleira toda).
  double get larguraMax => switch (this) {
    FormaVolume.caixa => 60,
    FormaVolume.urna => 46,
    FormaVolume.pote => 40,
    FormaVolume.vela => 26,
    FormaVolume.pacote => 62,
    FormaVolume.saco => 50,
    FormaVolume.frasco => 32,
    FormaVolume.galao => 46,
    FormaVolume.pneu => 80,
    FormaVolume.vaso => 52,
    FormaVolume.rolo => 36,
  };

  bool get variaLargura => this == FormaVolume.caixa || this == FormaVolume.pacote || this == FormaVolume.saco;

  /// Altura do volume (0 a 1 da altura livre), variando um pouco por posição.
  double altura(int v) => switch (this) {
    FormaVolume.caixa => .62 + v * .07,
    FormaVolume.urna => .95,
    FormaVolume.pote => .82,
    FormaVolume.vela => .78,
    FormaVolume.pacote => .5 + v * .06,
    FormaVolume.saco => .72 + v * .05,
    FormaVolume.frasco => .8,
    FormaVolume.galao => .76,
    FormaVolume.rolo => .8,
    FormaVolume.vaso => .98,
    FormaVolume.pneu => 1,
  };
}

/// Desenha um volume no retângulo da frente. `d` é a profundidade (para cima
/// e para o lado do ponto de fuga): tampa e lateral saem do retângulo.
class _VolumePainter extends CustomPainter {
  _VolumePainter({required this.forma, required this.d, required this.tom, required this.escuro, required this.icone, this.pilha = 1});
  final FormaVolume forma;
  final Offset d;
  final int tom;
  final bool escuro;
  final IconData? icone;
  final int pilha;

  Color _c(Color c) => escuro ? Color.lerp(c, const Color(0xFF1C222B), .3)! : c;

  @override
  void paint(Canvas canvas, Size size) {
    final f = Offset.zero & size;
    switch (forma) {
      case FormaVolume.caixa:
        _caixa(canvas, f);
      case FormaVolume.urna:
        _urna(canvas, f);
      case FormaVolume.pote:
        _pote(canvas, f);
      case FormaVolume.vela:
        _vela(canvas, f);
      case FormaVolume.pacote:
        _pacote(canvas, f);
      case FormaVolume.saco:
        _saco(canvas, f);
      case FormaVolume.frasco:
        _frasco(canvas, f);
      case FormaVolume.galao:
        _galao(canvas, f);
      case FormaVolume.pneu:
        _pneu(canvas, f);
      case FormaVolume.vaso:
        _vaso(canvas, f);
      case FormaVolume.rolo:
        _rolo(canvas, f);
    }
  }

  /// Bloco: tampa, lateral, frente com degradê e contorno.
  void _bloco(Canvas c, Rect f, Color cor) {
    c.drawPath(_quad(f.topLeft, f.topRight, f.topRight + d, f.topLeft + d), Paint()..color = _c(Color.lerp(cor, Colors.white, .22)!));
    final borda = d.dx >= 0 ? f.right : f.left;
    if (d.dx.abs() > .5) {
      c.drawPath(_quad(Offset(borda, f.top), Offset(borda, f.top) + d, Offset(borda, f.bottom) + d, Offset(borda, f.bottom)), Paint()..color = _c(Color.lerp(cor, Colors.black, .28)!));
    }
    c.drawRect(
      f,
      Paint()
        ..shader = LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [_c(Color.lerp(cor, Colors.white, .06)!), _c(Color.lerp(cor, Colors.black, .1)!)]).createShader(f),
    );
    c.drawRect(
      f,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = .8
        ..color = _c(Color.lerp(cor, Colors.black, .3)!),
    );
  }

  void _icone(Canvas c, Offset centro, double tam, Color cor) {
    final i = icone;
    if (i == null || tam < 9 || escuro) return;
    final tp = TextPainter(
      text: TextSpan(
        text: String.fromCharCode(i.codePoint),
        style: TextStyle(fontFamily: i.fontFamily, package: i.fontPackage, fontSize: tam, color: cor),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(c, centro - Offset(tp.width / 2, tp.height / 2));
  }

  void _caixa(Canvas c, Rect f) {
    const tons = [Color(0xFFC9A574), Color(0xFFD1AE7F), Color(0xFFBF9A68)];
    final cor = tons[tom];
    _bloco(c, f, cor);
    final meio = f.center.dx;
    final fita = Paint()..color = _c(const Color(0x55FFF3DC));
    c.drawPath(_quad(Offset(meio - 4, f.top), Offset(meio + 4, f.top), Offset(meio + 4, f.top) + d, Offset(meio - 4, f.top) + d), fita);
    final aba = f.top + f.height * .2;
    c.drawLine(
      Offset(f.left, aba),
      Offset(f.right, aba),
      Paint()
        ..color = _c(Color.lerp(cor, Colors.black, .22)!)
        ..strokeWidth = 1,
    );
    c.drawRect(Rect.fromLTWH(meio - 4, f.top, 8, f.height * .2 + 4), fita);
    // carimbo da categoria
    _icone(c, Offset(meio, f.top + f.height * .6), (f.shortestSide * .42).clamp(0, 26), const Color(0x8A5B3A17));
  }

  /// Urna funerária em pé, de frente para o corredor: o desenho clássico,
  /// largo nos ombros e estreito nos pés, com a tampa em relevo e as alças.
  void _urna(Canvas c, Rect f) {
    const tons = [Color(0xFF8A5A2E), Color(0xFF6F4524), Color(0xFFE9E4DA)];
    final cor = tons[tom];
    Path silhueta(Rect r) => Path()
      ..moveTo(r.left + r.width * .2, r.top)
      ..lineTo(r.right - r.width * .2, r.top)
      ..lineTo(r.right, r.top + r.height * .26)
      ..lineTo(r.right - r.width * .24, r.bottom)
      ..lineTo(r.left + r.width * .24, r.bottom)
      ..lineTo(r.left, r.top + r.height * .26)
      ..close();
    // espessura (para dentro da prateleira)
    c.drawPath(silhueta(f.shift(d)), Paint()..color = _c(Color.lerp(cor, Colors.black, .4)!));
    final ombro = d.dx >= 0 ? Offset(f.right, f.top + f.height * .26) : Offset(f.left, f.top + f.height * .26);
    final pe = d.dx >= 0 ? Offset(f.right - f.width * .24, f.bottom) : Offset(f.left + f.width * .24, f.bottom);
    final topo = d.dx >= 0 ? Offset(f.right - f.width * .2, f.top) : Offset(f.left + f.width * .2, f.top);
    c.drawPath(_quad(topo, ombro, ombro + d, topo + d), Paint()..color = _c(Color.lerp(cor, Colors.black, .18)!));
    c.drawPath(_quad(ombro, pe, pe + d, ombro + d), Paint()..color = _c(Color.lerp(cor, Colors.black, .3)!));
    final tl = Offset(f.left + f.width * .2, f.top);
    final tr = Offset(f.right - f.width * .2, f.top);
    c.drawPath(_quad(tl, tr, tr + d, tl + d), Paint()..color = _c(Color.lerp(cor, Colors.white, .2)!));
    // frente com brilho de verniz
    final frente = silhueta(f);
    c.drawPath(
      frente,
      Paint()
        ..shader = LinearGradient(
          colors: [_c(Color.lerp(cor, Colors.black, .1)!), _c(Color.lerp(cor, Colors.white, .16)!), _c(Color.lerp(cor, Colors.black, .14)!)],
          stops: const [0, .42, 1],
        ).createShader(f),
    );
    // tampa em relevo (a mesma silhueta, menor)
    final tampa = silhueta(Rect.fromLTRB(f.left + f.width * .12, f.top + f.height * .05, f.right - f.width * .12, f.bottom - f.height * .05));
    c.drawPath(
      tampa,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.1
        ..color = _c(Color.lerp(cor, Colors.black, .35)!),
    );
    // alças de metal nas laterais
    final metal = Paint()..color = _c(const Color(0xFFC9A24A));
    for (final y in [.36, .6]) {
      c.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(f.left + f.width * .04, f.top + f.height * y, 3, f.height * .09), const Radius.circular(1.5)), metal);
      c.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(f.right - f.width * .04 - 3, f.top + f.height * y, 3, f.height * .09), const Radius.circular(1.5)), metal);
    }
    c.drawPath(
      frente,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = .9
        ..color = _c(Color.lerp(cor, Colors.black, .45)!),
    );
  }

  /// Urna cinerária: bojo redondo, tampa e pegador.
  void _pote(Canvas c, Rect f) {
    const tons = [Color(0xFF9C7B4B), Color(0xFF6F7F8F), Color(0xFFE4E0D8)];
    final cor = tons[tom];
    final w = f.width;
    final h = f.height;
    final corpo = Path()
      ..moveTo(f.left + w * .3, f.top + h * .2)
      ..cubicTo(f.left - w * .05, f.top + h * .35, f.left + w * .02, f.bottom - h * .12, f.left + w * .25, f.bottom - h * .06)
      ..lineTo(f.left + w * .22, f.bottom)
      ..lineTo(f.right - w * .22, f.bottom)
      ..lineTo(f.right - w * .25, f.bottom - h * .06)
      ..cubicTo(f.right - w * .02, f.bottom - h * .12, f.right + w * .05, f.top + h * .35, f.right - w * .3, f.top + h * .2)
      ..close();
    final luz = d.dx >= 0 ? [Color.lerp(cor, Colors.white, .3)!, cor, Color.lerp(cor, Colors.black, .35)!] : [Color.lerp(cor, Colors.black, .35)!, cor, Color.lerp(cor, Colors.white, .3)!];
    final pintura = Paint()..shader = LinearGradient(colors: [for (final x in luz) _c(x)]).createShader(f);
    c.drawPath(corpo, pintura);
    final tampa = Rect.fromLTRB(f.left + w * .24, f.top + h * .1, f.right - w * .24, f.top + h * .22);
    c.drawRRect(RRect.fromRectAndRadius(tampa, Radius.circular(tampa.height / 2)), pintura);
    c.drawCircle(Offset(f.center.dx, f.top + h * .07), w * .08, Paint()..color = _c(Color.lerp(cor, Colors.black, .2)!));
    c.drawLine(
      Offset(f.left + w * .14, f.top + h * .55),
      Offset(f.right - w * .14, f.top + h * .55),
      Paint()
        ..color = _c(Color.lerp(cor, Colors.white, .45)!)
        ..strokeWidth = 1.2,
    );
  }

  /// Vela de 7 dias: copo branco alto com a faixa e o pavio.
  void _vela(Canvas c, Rect f) {
    const cor = Color(0xFFF4F0E6);
    final oval = (f.width * .45).clamp(4, 10).toDouble();
    final corpo = Rect.fromLTRB(f.left, f.top + oval / 2, f.right, f.bottom);
    c.drawRect(
      corpo,
      Paint()
        ..shader = LinearGradient(
          colors: [_c(Color.lerp(cor, Colors.black, .2)!), _c(Colors.white), _c(cor), _c(Color.lerp(cor, Colors.black, .28)!)],
          stops: const [0, .3, .62, 1],
        ).createShader(corpo),
    );
    c.drawRect(Rect.fromLTRB(corpo.left, corpo.top + corpo.height * .55, corpo.right, corpo.top + corpo.height * .78), Paint()..color = _c(const Color(0xBFB63A3A)));
    final topo = Rect.fromCenter(center: Offset(f.center.dx, corpo.top), width: f.width, height: oval);
    c.drawOval(topo, Paint()..color = _c(const Color(0xFFFFFDF7)));
    c.drawLine(
      topo.center,
      topo.center - const Offset(0, 5),
      Paint()
        ..color = _c(const Color(0xFF3A3A3A))
        ..strokeWidth = 1.4,
    );
  }

  void _pacote(Canvas c, Rect f) {
    const cor = Color(0xFFDDE3EA);
    _bloco(c, f, cor);
    final faixa = Rect.fromLTRB(f.left, f.top + f.height * .3, f.right, f.top + f.height * .72);
    c.drawRect(faixa, Paint()..color = _c(const Color(0xFF7D8DA1)));
    _icone(c, faixa.center, (faixa.height * .8).clamp(0, 22), Colors.white);
    // brilho do plástico
    c.drawPath(
      _quad(Offset(f.left + f.width * .08, f.top), Offset(f.left + f.width * .22, f.top), Offset(f.left + f.width * .1, f.bottom), Offset(f.left, f.bottom)),
      Paint()..color = Colors.white.withValues(alpha: escuro ? .08 : .3),
    );
  }

  void _saco(Canvas c, Rect f) {
    const cor = Color(0xFFE6DCC4);
    final corpo = RRect.fromRectAndCorners(
      Rect.fromLTRB(f.left, f.top + f.height * .2, f.right, f.bottom),
      topLeft: const Radius.circular(6),
      topRight: const Radius.circular(6),
      bottomLeft: const Radius.circular(10),
      bottomRight: const Radius.circular(10),
    );
    final boca = Path()
      ..moveTo(f.left + f.width * .12, f.top + f.height * .22)
      ..quadraticBezierTo(f.center.dx - f.width * .12, f.top + f.height * .16, f.center.dx - f.width * .08, f.top + f.height * .04)
      ..lineTo(f.center.dx + f.width * .08, f.top + f.height * .04)
      ..quadraticBezierTo(f.center.dx + f.width * .12, f.top + f.height * .16, f.right - f.width * .12, f.top + f.height * .22)
      ..close();
    final luz = d.dx >= 0 ? [Color.lerp(cor, Colors.white, .2)!, cor, Color.lerp(cor, Colors.black, .25)!] : [Color.lerp(cor, Colors.black, .25)!, cor, Color.lerp(cor, Colors.white, .2)!];
    final sombreado = Paint()..shader = LinearGradient(colors: [for (final x in luz) _c(x)]).createShader(f);
    c.drawPath(boca, sombreado);
    c.drawRRect(corpo, sombreado);
    c.drawRect(Rect.fromLTWH(f.center.dx - f.width * .1, f.top + f.height * .06, f.width * .2, 3), Paint()..color = _c(const Color(0xFF8B6A3E)));
    _icone(c, Offset(f.center.dx, f.top + f.height * .6), (f.shortestSide * .4).clamp(0, 24), const Color(0x8A6B5332));
  }

  void _frasco(Canvas c, Rect f) {
    const cor = Color(0xFFB0702C);
    final corpo = RRect.fromRectAndRadius(Rect.fromLTRB(f.left + f.width * .06, f.top + f.height * .3, f.right - f.width * .06, f.bottom), const Radius.circular(5));
    final pescoco = Rect.fromLTRB(f.center.dx - f.width * .17, f.top + f.height * .12, f.center.dx + f.width * .17, f.top + f.height * .32);
    final ombro = Path()
      ..moveTo(corpo.left, corpo.top + 6)
      ..quadraticBezierTo(corpo.left, pescoco.bottom, pescoco.left, pescoco.bottom - 2)
      ..lineTo(pescoco.right, pescoco.bottom - 2)
      ..quadraticBezierTo(corpo.right, pescoco.bottom, corpo.right, corpo.top + 6)
      ..close();
    final vidro = Paint()
      ..shader = LinearGradient(
        colors: [_c(Color.lerp(cor, Colors.black, .2)!), _c(Color.lerp(cor, Colors.white, .15)!), _c(Color.lerp(cor, Colors.black, .3)!)],
        stops: const [0, .35, 1],
      ).createShader(f);
    c.drawRect(pescoco, vidro);
    c.drawPath(ombro, vidro);
    c.drawRRect(corpo, vidro);
    c.drawRRect(
      RRect.fromRectAndRadius(Rect.fromLTRB(f.center.dx - f.width * .21, f.top, f.center.dx + f.width * .21, f.top + f.height * .14), const Radius.circular(2)),
      Paint()..color = _c(const Color(0xFF37414D)),
    );
    final rotulo = Rect.fromLTRB(corpo.left, corpo.top + corpo.height * .3, corpo.right, corpo.top + corpo.height * .72);
    c.drawRect(rotulo, Paint()..color = _c(const Color(0xFFF4F1EA)));
    c.drawRect(Rect.fromLTWH(corpo.left + corpo.width * .18, corpo.top + 4, 3, corpo.height - 8), Paint()..color = Colors.white.withValues(alpha: escuro ? .06 : .35));
    _icone(c, rotulo.center, (rotulo.height * .8).clamp(0, 16), const Color(0xFF6B7684));
  }

  void _galao(Canvas c, Rect f) {
    const cor = Color(0xFFEDF0F3);
    final corpo = Rect.fromLTRB(f.left, f.top + f.height * .16, f.right, f.bottom);
    _bloco(c, corpo, cor);
    c.drawRRect(
      RRect.fromRectAndRadius(Rect.fromLTRB(f.right - f.width * .5, f.top, f.right - f.width * .1, f.top + f.height * .22), const Radius.circular(5)),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.5
        ..color = _c(const Color(0xFFCDD3DA)),
    );
    c.drawRect(Rect.fromLTRB(f.left + f.width * .12, f.top + f.height * .06, f.left + f.width * .34, f.top + f.height * .17), Paint()..color = _c(const Color(0xFF3B5B86)));
    final rotulo = Rect.fromLTRB(corpo.left + corpo.width * .14, corpo.top + corpo.height * .3, corpo.right - corpo.width * .14, corpo.top + corpo.height * .75);
    c.drawRect(rotulo, Paint()..color = _c(const Color(0xFFDCE6F2)));
    _icone(c, rotulo.center, (rotulo.shortestSide * .8).clamp(0, 18), const Color(0xFF3B5B86));
  }

  void _pneu(Canvas c, Rect f) {
    final h = f.height / pilha;
    const borracha = Color(0xFF2A2D32);
    for (var i = 0; i < pilha; i++) {
      final r = Rect.fromLTWH(f.left, f.bottom - h * (i + 1), f.width, h);
      c.drawRRect(
        RRect.fromRectAndRadius(r, Radius.circular(h * .45)),
        Paint()..shader = LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [_c(const Color(0xFF3A3E45)), _c(borracha), _c(const Color(0xFF1C1E22))]).createShader(r),
      );
      final sulco = Paint()
        ..color = _c(const Color(0xFF45494F))
        ..strokeWidth = 1.2;
      for (var x = r.left + 6; x < r.right - 4; x += 6) {
        c.drawLine(Offset(x, r.top + h * .22), Offset(x, r.bottom - h * .22), sulco);
      }
    }
    final topo = f.bottom - h * pilha;
    final face = Rect.fromCenter(center: Offset(f.center.dx + d.dx * .5, topo + d.dy * .5 + 2), width: f.width, height: -d.dy + 8);
    c.drawOval(face, Paint()..color = _c(const Color(0xFF34383E)));
    c.drawOval(
      face.deflate(1.5),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5
        ..color = _c(const Color(0xFF5A5F67)),
    );
    c.drawOval(Rect.fromCenter(center: face.center, width: face.width * .48, height: face.height * .48), Paint()..color = _c(const Color(0xFF141619)));
  }

  void _vaso(Canvas c, Rect f) {
    const terracota = Color(0xFFB4683F);
    final vasoTopo = f.top + f.height * .58;
    final vaso = Path()
      ..moveTo(f.left + f.width * .1, vasoTopo)
      ..lineTo(f.right - f.width * .1, vasoTopo)
      ..lineTo(f.right - f.width * .22, f.bottom)
      ..lineTo(f.left + f.width * .22, f.bottom)
      ..close();
    c.drawPath(vaso, Paint()..shader = LinearGradient(colors: [_c(Color.lerp(terracota, Colors.white, .12)!), _c(terracota), _c(Color.lerp(terracota, Colors.black, .25)!)]).createShader(f));
    c.drawRect(Rect.fromLTRB(f.left + f.width * .06, vasoTopo - 4, f.right - f.width * .06, vasoTopo + 3), Paint()..color = _c(const Color(0xFF9E5734)));
    // folhas
    final folhas = [const Color(0xFF5E8C4E), const Color(0xFF4A7A3E), const Color(0xFF6E9D5B)];
    for (var k = 0; k < 5; k++) {
      final cx = f.left + f.width * (.18 + k * .16);
      final cy = f.top + f.height * (.36 + (k.isEven ? .06 : -.02));
      c.save();
      c.translate(cx, cy);
      c.rotate((k - 2) * .35);
      c.drawOval(Rect.fromCenter(center: Offset.zero, width: f.width * .16, height: f.height * .34), Paint()..color = _c(folhas[k % 3]));
      c.restore();
    }
    // flores
    for (var k = 0; k < 3; k++) {
      final centro = Offset(f.left + f.width * (.28 + k * .22), f.top + f.height * (.16 + (k == 1 ? -.04 : .06)));
      final r = f.width * .075;
      for (var p = 0; p < 5; p++) {
        final a = p * 1.2566;
        c.drawCircle(centro + Offset(r * .9 * math.cos(a), r * .9 * math.sin(a)), r * .75, Paint()..color = _c(const Color(0xFFF7F4EC)));
      }
      c.drawCircle(centro, r * .45, Paint()..color = _c(const Color(0xFFE6BE5A)));
    }
  }

  void _rolo(Canvas c, Rect f) {
    const cor = Color(0xFFF2EEE6);
    final oval = (f.width * .5).clamp(4, 14).toDouble();
    final corpo = Rect.fromLTRB(f.left, f.top + oval / 2, f.right, f.bottom);
    c.drawRect(
      corpo,
      Paint()
        ..shader = LinearGradient(
          colors: [_c(Color.lerp(cor, Colors.black, .22)!), _c(Colors.white), _c(cor), _c(Color.lerp(cor, Colors.black, .3)!)],
          stops: const [0, .3, .6, 1],
        ).createShader(corpo),
    );
    final topo = Rect.fromCenter(center: Offset(f.center.dx, corpo.top), width: f.width, height: oval);
    c.drawOval(topo, Paint()..color = _c(const Color(0xFFFBF9F4)));
    c.drawOval(Rect.fromCenter(center: topo.center, width: topo.width * .32, height: topo.height * .32), Paint()..color = _c(const Color(0xFF9AA2AD)));
  }

  @override
  bool shouldRepaint(_VolumePainter old) => old.forma != forma || old.d != d || old.tom != tom || old.escuro != escuro || old.pilha != pilha || old.icone != icone;
}
