import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../tema/tokens.dart';
import 'mapa_calor.dart';
import 'movimento.dart';

part 'estantes_3d_posicao.dart';
part 'estantes_3d_volumes.dart';

/// Como os itens de uma categoria aparecem na prateleira do mapa 3D.
enum FormaVolume {
  caixa('Caixa de papelão', Icons.inventory_2_outlined),
  urna('Urna funerária', Icons.inventory_rounded),
  pote('Urna cinerária ou pote', Icons.emoji_food_beverage_outlined),
  vela('Vela', Icons.local_fire_department_outlined),
  pacote('Pacote ou fardo', Icons.shopping_bag_outlined),
  saco('Saco', Icons.grain_rounded),
  frasco('Frasco ou garrafa', Icons.science_outlined),
  galao('Galão', Icons.water_drop_outlined),
  pneu('Pneu', Icons.tire_repair_rounded),
  vaso('Vaso ou planta', Icons.local_florist_outlined),
  rolo('Rolo ou cilindro', Icons.view_week_outlined);

  const FormaVolume(this.rotulo, this.icone);
  final String rotulo;
  final IconData icone;
}

/// Tema de um corredor (a categoria que mais tem nele).
typedef TemaCorredor = ({String texto, IconData icone});

/// Estantes em 3D, vistas de dentro do galpão: um porta-paletes por corredor,
/// os níveis de baixo para cima, duas fileiras de volumes em cada posição (na
/// forma da categoria) e a situação na etiqueta, na luz e no selo que flutua.
/// A câmera fica reta: arraste para os lados para andar. Segure um volume e
/// arraste até uma posição livre para mudar o item de lugar.
class Estantes3D extends StatefulWidget {
  const Estantes3D({super.key, required this.corredores, required this.niveis, required this.celula, this.temas = const [], this.legenda = const [], this.aoMover, this.altura = 600});

  /// Nome de cada corredor. O que vem depois de "Corredor " vai em letra grande.
  final List<String> corredores;
  final int niveis;

  /// Posição do corredor e nível (nível 0 = o de baixo).
  final CelulaMapa Function(int corredor, int nivel) celula;

  /// Tema de cada corredor, na mesma ordem (nulo = sem tema).
  final List<TemaCorredor?> temas;
  final List<({Color cor, String texto})> legenda;

  /// Volume solto numa posição livre: a chave da célula, o corredor e o nível.
  final void Function(String chave, int corredor, int nivel)? aoMover;
  final double altura;

  @override
  State<Estantes3D> createState() => _Estantes3DState();
}

class _Estantes3DState extends State<Estantes3D> with SingleTickerProviderStateMixin {
  late final AnimationController _entrada = AnimationController(vsync: this, duration: const Duration(milliseconds: 1400));
  late final Animation<double> _caminho = Tween(begin: .05, end: .5).animate(CurvedAnimation(parent: _entrada, curve: Curves.easeOutCubic));
  double? _ponto;

  @override
  void initState() {
    super.initState();
    _entrada.forward();
  }

  @override
  void dispose() {
    _entrada.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final n = widget.corredores.length;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LayoutBuilder(
          builder: (context, c) => GestureDetector(
            onHorizontalDragUpdate: (d) => setState(() {
              _entrada.stop();
              _ponto = ((_ponto ?? _caminho.value) - d.delta.dx / c.maxWidth).clamp(-.1, 1.1);
            }),
            onDoubleTap: () => setState(() => _ponto = .5),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(Raio.g),
              child: SizedBox(
                height: widget.altura,
                child: AnimatedBuilder(
                  animation: _caminho,
                  builder: (context, _) {
                    final vp = _ponto ?? _caminho.value;
                    return CustomPaint(
                      painter: _GalpaoPainter(vp: vp),
                      child: Padding(
                        padding: EdgeInsets.fromLTRB(Espaco.g, Espaco.m, Espaco.g, widget.altura * .05),
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.bottomCenter,
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              for (var i = 0; i < n; i++)
                                Padding(
                                  padding: const EdgeInsets.symmetric(horizontal: 16),
                                  child: Entrada(
                                    atraso: Duration(milliseconds: 80 * i),
                                    child: _Estante(
                                      nome: widget.corredores[i],
                                      tema: i < widget.temas.length ? widget.temas[i] : null,
                                      niveis: widget.niveis,
                                      celula: (nv) => widget.celula(i, nv),
                                      aoReceber: widget.aoMover == null ? null : (chave, nv) => widget.aoMover!(chave, i, nv),
                                      dx: ((vp - (i + .5) / n) * 2.2 * _fundoMax).clamp(-_fundoMax, _fundoMax),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: Espaco.m),
        Wrap(
          spacing: Espaco.g,
          runSpacing: Espaco.p,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            for (final e in widget.legenda)
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 12,
                    height: 12,
                    decoration: BoxDecoration(color: e.cor, borderRadius: BorderRadius.circular(3)),
                  ),
                  const SizedBox(width: 6),
                  Text(e.texto, style: t.bodySmall),
                ],
              ),
            Text(widget.aoMover == null ? 'Arraste para andar pelo corredor' : 'Arraste para andar · segure um volume para mudar de lugar', style: t.bodySmall?.copyWith(color: Cores.textoFraco)),
          ],
        ),
      ],
    );
  }
}

// medidas da estante (em pontos, antes do FittedBox)
const _largura = 250.0;
const _vao = 124.0;
const _viga = 15.0;
const _montante = 9.0;
const _fundoMax = 36.0;
const _fundoY = -30.0;
const _margem = _fundoMax + 4;
const _topo = 34.0;

const _aco = Color(0xFF465364);
const _acoEscuro = Color(0xFF2E3744);
const _vigaCor = Color(0xFF9AA5B4);
const _deck = Color(0xFFD5DAE1);

class _Estante extends StatelessWidget {
  const _Estante({required this.nome, required this.tema, required this.niveis, required this.celula, required this.aoReceber, required this.dx});
  final String nome;
  final TemaCorredor? tema;
  final int niveis;
  final CelulaMapa Function(int nivel) celula;
  final void Function(String chave, int nivel)? aoReceber;
  final double dx;

  @override
  Widget build(BuildContext context) {
    final altura = niveis * (_vao + _viga) + _viga;
    final sigla = nome.replaceFirst(RegExp(r'^corredor\s*', caseSensitive: false), '');
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // placa do corredor, pendurada
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(width: 2, height: 14, color: _acoEscuro),
            const SizedBox(width: 90),
            Container(width: 2, height: 14, color: _acoEscuro),
          ],
        ),
        Container(
          width: 150,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
          decoration: BoxDecoration(
            color: _acoEscuro,
            borderRadius: BorderRadius.circular(7),
            boxShadow: const [BoxShadow(color: Color(0x33000000), blurRadius: 10, offset: Offset(0, 5))],
          ),
          child: Column(
            children: [
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    const Text(
                      'CORREDOR ',
                      style: TextStyle(color: Color(0xFFB8C2D0), fontWeight: FontWeight.w700, fontSize: 11, letterSpacing: 1),
                    ),
                    Text(
                      sigla,
                      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 24, height: 1.1),
                    ),
                  ],
                ),
              ),
              if (tema != null)
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(tema!.icone, size: 13, color: const Color(0xFFDCE2EA)),
                    const SizedBox(width: 5),
                    Flexible(
                      child: Text(
                        tema!.texto,
                        maxLines: 1,
                        softWrap: false,
                        overflow: TextOverflow.fade,
                        style: const TextStyle(color: Color(0xFFDCE2EA), fontWeight: FontWeight.w600, fontSize: 11),
                      ),
                    ),
                  ],
                ),
            ],
          ),
        ),
        const SizedBox(height: 6),
        SizedBox(
          width: _largura + _margem * 2,
          height: altura + _topo + 10,
          child: CustomPaint(
            painter: _EstruturaPainter(niveis: niveis, dx: dx),
            child: Padding(
              padding: const EdgeInsets.only(left: _margem, right: _margem, top: _topo),
              child: SizedBox(
                width: _largura,
                child: Column(
                  children: [
                    const SizedBox(height: _viga),
                    for (var n = niveis - 1; n >= 0; n--) ...[
                      SizedBox(
                        height: _vao,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: _montante),
                          child: _Posicao(dados: celula(n), dx: dx, aoReceber: aoReceber == null ? null : (chave) => aoReceber!(chave, n)),
                        ),
                      ),
                      SizedBox(
                        height: _viga,
                        child: _EtiquetaViga(dados: celula(n)),
                      ),
                    ],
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

/// Montantes com furos, contraventamento na lateral que se vê, vigas, deck
/// aramado e a sombra no chão. A profundidade aponta para o ponto de fuga.
class _EstruturaPainter extends CustomPainter {
  _EstruturaPainter({required this.niveis, required this.dx});
  final int niveis;
  final double dx;

  @override
  void paint(Canvas canvas, Size size) {
    const x0 = _margem;
    const x1 = _margem + _largura;
    const y0 = _topo;
    final altura = niveis * (_vao + _viga) + _viga;
    final y1 = y0 + altura;
    double vigaY(int i) => y0 + i * (_vao + _viga);
    final f = Offset(dx, _fundoY);

    // sombra no chão
    canvas.drawPath(
      _quad(Offset(x0 - 8, y1 + 6), Offset(x1 + 8, y1 + 6), Offset(x1 + 8, y1 + 6) + f, Offset(x0 - 8, y1 + 6) + f),
      Paint()
        ..color = const Color(0x45000000)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10),
    );

    // fundo: montantes e vigas de trás, mais claros (estão longe)
    final longe = Paint()..color = Color.lerp(_aco, const Color(0xFFE6EAF0), .4)!;
    for (final x in [x0, x1 - _montante]) {
      canvas.drawRect(Rect.fromLTWH(x + dx, y0 + _fundoY, _montante, altura), longe);
    }
    for (var i = 0; i <= niveis; i++) {
      canvas.drawRect(Rect.fromLTWH(x0 + dx, vigaY(i) + _fundoY, _largura, _viga * .7), Paint()..color = Color.lerp(_vigaCor, const Color(0xFFE6EAF0), .45)!);
    }

    // lateral que se vê, com o contraventamento em zigue-zague
    final lx = dx >= 0 ? x1 - _montante / 2 : x0 + _montante / 2;
    final braco = Paint()
      ..color = Color.lerp(_aco, const Color(0xFFE6EAF0), .2)!
      ..strokeWidth = 2.2;
    const passo = 50.0;
    var frente = true;
    for (var y = y0 + 8; y < y1 - passo / 2; y += passo) {
      final a = frente ? Offset(lx, y) : Offset(lx + dx, y + _fundoY);
      final b = frente ? Offset(lx + dx, y + passo + _fundoY) : Offset(lx, y + passo);
      canvas.drawLine(a, b, braco);
      frente = !frente;
    }

    // decks aramados e a sombra que cada viga faz no vão de baixo
    final malha = Paint()
      ..color = const Color(0xFFB5BDC8)
      ..strokeWidth = .8;
    for (var i = 0; i <= niveis; i++) {
      final y = vigaY(i);
      canvas.drawPath(_quad(Offset(x0, y), Offset(x1, y), Offset(x1, y) + f, Offset(x0, y) + f), Paint()..color = _deck);
      for (var k = 1; k < 14; k++) {
        final x = x0 + _largura * k / 14;
        canvas.drawLine(Offset(x, y), Offset(x, y) + f, malha);
      }
      for (final p in [.33, .66]) {
        canvas.drawLine(Offset(x0, y) + f * p, Offset(x1, y) + f * p, malha);
      }
      if (i < niveis) {
        final r = Rect.fromLTWH(x0 + _montante, y + _viga, _largura - _montante * 2, 30);
        canvas.drawRect(r, Paint()..shader = const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0x2E000000), Color(0x00000000)]).createShader(r));
      }
    }

    // vigas da frente
    for (var i = 0; i <= niveis; i++) {
      final r = Rect.fromLTWH(x0, vigaY(i), _largura, _viga);
      canvas.drawRect(
        r,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color.lerp(_vigaCor, Colors.white, .3)!, _vigaCor, Color.lerp(_vigaCor, Colors.black, .2)!],
          ).createShader(r),
      );
    }

    // montantes da frente, com a face lateral, os furos e a sapata
    for (final x in [x0, x1 - _montante]) {
      final borda = dx >= 0 ? x + _montante : x;
      canvas.drawPath(_quad(Offset(borda, y0), Offset(borda, y0) + f * .25, Offset(borda, y1) + f * .25, Offset(borda, y1)), Paint()..color = _acoEscuro);
      final r = Rect.fromLTWH(x, y0, _montante, altura + 4);
      canvas.drawRect(r, Paint()..shader = const LinearGradient(colors: [Color(0xFF5A687B), _aco, Color(0xFF3A4554)]).createShader(r));
      final furo = Paint()..color = _acoEscuro;
      for (var y = y0 + 6; y < y1 - 4; y += 10) {
        canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(x + 3, y, 3, 5), const Radius.circular(1)), furo);
      }
      canvas.drawRect(Rect.fromLTWH(x - 3, y1 + 2, _montante + 6, 4), Paint()..color = _acoEscuro);
    }
  }

  @override
  bool shouldRepaint(_EstruturaPainter old) => old.dx != dx || old.niveis != niveis;
}

Path _quad(Offset a, Offset b, Offset c, Offset d) => Path()
  ..moveTo(a.dx, a.dy)
  ..lineTo(b.dx, b.dy)
  ..lineTo(c.dx, c.dy)
  ..lineTo(d.dx, d.dy)
  ..close();

/// Parede e piso do galpão, com as linhas do piso indo para o ponto de fuga.
class _GalpaoPainter extends CustomPainter {
  _GalpaoPainter({required this.vp});
  final double vp;

  @override
  void paint(Canvas canvas, Size size) {
    final chao = size.height * .8;
    final parede = Rect.fromLTWH(0, 0, size.width, chao);
    canvas.drawRect(parede, Paint()..shader = const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xFFF3F5F8), Color(0xFFE3E7ED)]).createShader(parede));
    canvas.drawRect(Rect.fromLTWH(0, chao - 10, size.width, 10), Paint()..color = const Color(0xFFD3D9E1));
    final piso = Rect.fromLTWH(0, chao, size.width, size.height - chao);
    canvas.drawRect(piso, Paint()..shader = const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xFFC9CFD8), Color(0xFFB4BCC7)]).createShader(piso));
    final fuga = Offset(size.width * vp, size.height * .42);
    final linha = Paint()
      ..color = const Color(0x22FFFFFF)
      ..strokeWidth = 1.2;
    canvas.save();
    canvas.clipRect(piso);
    for (var k = -6; k <= 16; k++) {
      canvas.drawLine(Offset(size.width * k / 10, size.height), fuga, linha);
    }
    for (var k = 1; k <= 4; k++) {
      final y = chao + (size.height - chao) * (k * k) / 16;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), linha);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_GalpaoPainter old) => old.vp != vp;
}
