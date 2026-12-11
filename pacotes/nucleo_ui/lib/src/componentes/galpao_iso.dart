import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../tema/tokens.dart';
import 'mapa_calor.dart';

/// Galpão em isométrico (o "Warehouse" dos apps): piso claro com os caminhos
/// em azul, uma estante por corredor com as caixas de cada nível (azul =
/// ocupada, branca = livre, laranja e vermelho só para status) e o corredor
/// escolhido em destaque, com o cartão de capacidade flutuando em cima.
///
/// Desenhado em tela (sem WebGL): é o mapa do celular e funciona igual nos
/// testes. Toque numa estante para escolher o corredor; pinça para aproximar.
class GalpaoIso extends StatelessWidget {
  const GalpaoIso({super.key, required this.siglas, required this.niveis, required this.celula, required this.selecionado, required this.aoSelecionar, this.altura = 340});

  /// Sigla de cada corredor (A, B, C...).
  final List<String> siglas;
  final int niveis;

  /// Célula do corredor [c] e nível [n] (0 = o de baixo).
  final CelulaMapa Function(int c, int n) celula;
  final int? selecionado;
  final ValueChanged<int> aoSelecionar;
  final double altura;

  /// Cor da caixa ocupada: a da marca um pouco mais viva, como nos apps de
  /// galpão (use a mesma na legenda).
  static Color corCaixa(Color marca) => Color.lerp(marca, const Color(0xFF3D6BFF), .35)!;

  @override
  Widget build(BuildContext context) {
    final cor = Theme.of(context).colorScheme.primary;
    return SizedBox(
      height: altura,
      child: LayoutBuilder(
        builder: (context, c) {
          final cena = _Cena.montar(siglas.length, niveis, Size(c.maxWidth, altura));
          final sel = selecionado;
          Widget? cartao;
          if (sel != null && sel < siglas.length) {
            final ocupadas = [
              for (var n = 0; n < niveis; n++)
                if (!celula(sel, n).vazia) n,
            ].length;
            final topo = cena.topoDa(sel);
            const largura = 168.0;
            final esquerda = (topo.dx - largura / 2).clamp(Espaco.p, c.maxWidth - largura - Espaco.p).toDouble();
            cartao = Positioned(
              left: esquerda,
              top: (topo.dy - 78).clamp(Espaco.p, altura - 80).toDouble(),
              width: largura,
              child: IgnorePointer(
                child: _CartaoCapacidade(titulo: 'Corredor ${siglas[sel]}', ocupadas: ocupadas, total: niveis, cor: cor),
              ),
            );
          }
          return ClipRRect(
            borderRadius: BorderRadius.circular(Raio.xg),
            child: Stack(
              children: [
                Positioned.fill(
                  child: InteractiveViewer(
                    minScale: 1,
                    maxScale: 3,
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTapUp: (d) {
                        final i = cena.estanteEm(d.localPosition);
                        if (i != null) aoSelecionar(i);
                      },
                      child: Semantics(
                        label: 'Galpão com ${siglas.length} corredores. Toque numa estante para ver a capacidade.',
                        child: CustomPaint(
                          size: Size(c.maxWidth, altura),
                          painter: _PintorGalpao(cena: cena, niveis: niveis, celula: celula, selecionado: sel, cor: cor, siglas: siglas),
                        ),
                      ),
                    ),
                  ),
                ),
                ?cartao,
              ],
            ),
          );
        },
      ),
    );
  }
}

class _CartaoCapacidade extends StatelessWidget {
  const _CartaoCapacidade({required this.titulo, required this.ocupadas, required this.total, required this.cor});
  final String titulo;
  final int ocupadas;
  final int total;
  final Color cor;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.fromLTRB(Espaco.m, Espaco.p + 2, Espaco.m, Espaco.m),
      decoration: BoxDecoration(
        color: Cores.superficie.withValues(alpha: .94),
        borderRadius: BorderRadius.circular(Raio.m),
        boxShadow: [BoxShadow(color: const Color(0xFF0F172A).withValues(alpha: .12), blurRadius: 18, offset: const Offset(0, 6))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('Capacidade · $titulo', style: t.bodySmall?.copyWith(fontSize: 11.5)),
          Text('$ocupadas/$total', style: t.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
          const SizedBox(height: Espaco.xs),
          ClipRRect(
            borderRadius: BorderRadius.circular(Raio.total),
            child: LinearProgressIndicator(value: total == 0 ? 0 : ocupadas / total, minHeight: 5, color: cor, backgroundColor: cor.withValues(alpha: .12)),
          ),
        ],
      ),
    );
  }
}

/// Posição das estantes e a projeção isométrica, iguais no desenho e no toque.
class _Cena {
  _Cena._(this.escala, this.desloc, this.estantes, this.larguraPiso, this.fundoPiso, this._niveis);

  static final _c30 = math.cos(math.pi / 6);

  /// Medidas de uma estante (largura no x, fundo no y) e da altura de um nível.
  static const larg = 1.7, fundo = 1.0, nivel = .62, corredor = .7, rua = 1.1;

  final double escala;
  final Offset desloc;

  /// Origem (x, y) de cada estante no piso.
  final List<Offset> estantes;

  static Offset _iso(double x, double y, double z) => Offset((x - y) * _c30, (x + y) * .5 - z);

  Offset p(double x, double y, double z) => _iso(x, y, z) * escala + desloc;

  /// Colunas no x; quando são muitas, as estantes vão para trás em fileiras.
  static _Cena montar(int n, int niveis, Size tamanho) {
    final colunas = n <= 3 ? math.max(n, 1) : (n <= 8 ? 4 : 5);
    final origens = <Offset>[for (var i = 0; i < n; i++) Offset((i % colunas) * (larg + corredor), (i ~/ colunas) * (fundo + rua))];
    final fileiras = (n / colunas).ceil();
    // piso com folga em volta, para os caminhos e os paletes soltos
    final w = colunas * (larg + corredor) - corredor + .5, d = fileiras * (fundo + rua) + .9;
    final pontos = [_iso(-.6, -.6, 0), _iso(w, -.6, 0), _iso(-.6, d, 0), _iso(w, d, 0), _iso(-.6, -.6, niveis * nivel + .3), _iso(w, -.6, niveis * nivel + .3)];
    final minX = pontos.map((o) => o.dx).reduce(math.min), maxX = pontos.map((o) => o.dx).reduce(math.max);
    final minY = pontos.map((o) => o.dy).reduce(math.min), maxY = pontos.map((o) => o.dy).reduce(math.max);
    final escala = math.min(tamanho.width / (maxX - minX), tamanho.height / (maxY - minY)) * .98;
    final desloc = Offset((tamanho.width - (maxX - minX) * escala) / 2 - minX * escala, (tamanho.height - (maxY - minY) * escala) / 2 - minY * escala);
    return _Cena._(escala, desloc, origens, w, d, niveis);
  }

  /// Tamanho do piso (no x e no y).
  final double larguraPiso, fundoPiso;
  final int _niveis;

  /// Ponto de cima do meio da estante (onde o cartão flutua).
  Offset topoDa(int i) {
    final o = estantes[i];
    return p(o.dx + larg / 2, o.dy + fundo / 2, _niveis * nivel + .15);
  }

  Path contornoDa(int i) {
    final o = estantes[i];
    final x0 = o.dx, y0 = o.dy, x1 = o.dx + larg, y1 = o.dy + fundo, z1 = _niveis * nivel + .1;
    return Path()..addPolygon([p(x0, y0, z1), p(x1, y0, z1), p(x1, y0, 0), p(x1, y1, 0), p(x0, y1, 0), p(x0, y1, z1)], true);
  }

  /// Qual estante está sob o dedo (a da frente ganha).
  int? estanteEm(Offset ponto) {
    int? achou;
    for (var i = 0; i < estantes.length; i++) {
      if (contornoDa(i).contains(ponto)) achou = i;
    }
    return achou;
  }
}

class _PintorGalpao extends CustomPainter {
  _PintorGalpao({required this.cena, required this.niveis, required this.celula, required this.selecionado, required this.cor, required this.siglas});
  final _Cena cena;
  final int niveis;
  final CelulaMapa Function(int c, int n) celula;
  final int? selecionado;
  final Color cor;
  final List<String> siglas;

  Path _face(List<Offset> pts) => Path()..addPolygon(pts, true);

  void _bloco(Canvas canvas, double x, double y, double z, double l, double f, double a, Color base, {double opacidade = 1, bool aresta = true}) {
    final x1 = x + l, y1 = y + f, z1 = z + a;
    final p = cena.p;
    Color c(Color k) => k.withValues(alpha: opacidade);
    canvas.drawPath(_face([p(x, y1, z1), p(x1, y1, z1), p(x1, y1, z), p(x, y1, z)]), Paint()..color = c(Color.lerp(base, Colors.white, .04)!));
    canvas.drawPath(_face([p(x1, y, z1), p(x1, y1, z1), p(x1, y1, z), p(x1, y, z)]), Paint()..color = c(Color.lerp(base, Colors.black, .14)!));
    canvas.drawPath(_face([p(x, y, z1), p(x1, y, z1), p(x1, y1, z1), p(x, y1, z1)]), Paint()..color = c(Color.lerp(base, Colors.white, .32)!));
    if (aresta) {
      canvas.drawLine(
        p(x1, y1, z1),
        p(x1, y1, z),
        Paint()
          ..color = Colors.white.withValues(alpha: .6 * opacidade)
          ..strokeWidth = math.max(.6, cena.escala * .012),
      );
    }
  }

  @override
  void paint(Canvas canvas, Size size) {
    final p = cena.p;
    final w = cena.larguraPiso, d = cena.fundoPiso;
    // piso
    final piso = _face([p(-.6, -.6, 0), p(w, -.6, 0), p(w, d, 0), p(-.6, d, 0)]);
    canvas.drawPath(piso, Paint()..color = const Color(0xFFEEF1F8));
    // caminhos em azul claro: um na frente de cada fileira e um ao lado
    final caminho = Paint()..color = cor.withValues(alpha: .16);
    final fileiras = <double>{for (final o in cena.estantes) o.dy}.toList()..sort();
    for (final y in fileiras) {
      final yy = y + _Cena.fundo + .42;
      canvas.drawPath(_face([p(-.6, yy, 0), p(w, yy, 0), p(w, yy + .26, 0), p(-.6, yy + .26, 0)]), caminho);
    }
    canvas.drawPath(_face([p(-.45, -.6, 0), p(-.2, -.6, 0), p(-.2, d, 0), p(-.45, d, 0)]), caminho);

    // paletes soltos na frente (o movimento do galpão)
    final branco = const Color(0xFFF7F8FC);
    final soltos = [Offset(w - .75, d - .62), Offset(.1, d - .55)];
    for (final o in soltos) {
      _bloco(canvas, o.dx, o.dy, 0, .62, .5, .3, branco);
      _bloco(canvas, o.dx + .06, o.dy + .05, .3, .5, .4, .24, branco);
    }

    // estantes de trás para a frente
    final ordem = [for (var i = 0; i < cena.estantes.length; i++) i]
      ..sort((a, b) {
        final oa = cena.estantes[a], ob = cena.estantes[b];
        return (oa.dx + oa.dy).compareTo(ob.dx + ob.dy);
      });
    const poste = Color(0xFF3C4A73);
    // caixa ocupada: a cor da marca um pouco mais viva, como nos apps de galpão
    final caixa = GalpaoIso.corCaixa(cor);
    for (final i in ordem) {
      final o = cena.estantes[i];
      final sel = selecionado == i;
      // destaque do corredor escolhido: caixa de vidro azul em volta
      if (sel) {
        _bloco(canvas, o.dx - .08, o.dy - .08, 0, _Cena.larg + .16, _Cena.fundo + .16, niveis * _Cena.nivel + .14, cor, opacidade: .14, aresta: false);
      }
      for (var n = 0; n < niveis; n++) {
        final z = n * _Cena.nivel;
        // prateleira (chapa) e as caixas do nível
        _bloco(canvas, o.dx, o.dy, z, _Cena.larg, _Cena.fundo, .04, const Color(0xFFB8C2D9));
        final cel = celula(i, n);
        final base = cel.vazia ? branco : (cel.cor == Cores.perigo || cel.cor == Cores.alerta ? cel.cor : caixa);
        final quantas = cel.vazia ? 1 : (cel.volumes >= 4 ? 3 : (cel.volumes >= 2 ? 2 : 1));
        final lc = (_Cena.larg - .16) / 3;
        for (var k = 0; k < quantas; k++) {
          _bloco(canvas, o.dx + .06 + k * (lc + .02), o.dy + .1, z + .04, lc - .02, _Cena.fundo - .2, _Cena.nivel - .12, base, opacidade: cel.vazia ? .7 : 1);
        }
      }
      // postes da frente
      final topo = niveis * _Cena.nivel + .06;
      final tinta = Paint()
        ..color = poste
        ..strokeWidth = math.max(1.2, cena.escala * .03)
        ..strokeCap = StrokeCap.round;
      for (final (x, y) in [(o.dx, o.dy + _Cena.fundo), (o.dx + _Cena.larg, o.dy + _Cena.fundo), (o.dx + _Cena.larg, o.dy)]) {
        canvas.drawLine(p(x, y, 0), p(x, y, topo), tinta);
      }
      if (sel) {
        canvas.drawPath(
          cena.contornoDa(i),
          Paint()
            ..color = cor.withValues(alpha: .7)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.6,
        );
      }
      // letra do corredor no piso, na frente da estante
      final letra = TextPainter(
        text: TextSpan(
          text: siglas[i],
          style: TextStyle(fontSize: math.max(10, cena.escala * .28), fontWeight: FontWeight.w800, color: sel ? cor : Cores.textoSuave),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      final pos = p(o.dx + _Cena.larg / 2, o.dy + _Cena.fundo + .2, 0);
      letra.paint(canvas, pos - Offset(letra.width / 2, letra.height / 2));
    }
  }

  @override
  bool shouldRepaint(_PintorGalpao old) => true;
}
