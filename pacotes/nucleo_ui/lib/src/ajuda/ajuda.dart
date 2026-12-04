import 'package:flutter/material.dart';

import '../tema/tokens.dart';

/// Um passo do "Como funciona" de uma tela.
///
/// [alvo] é o id de um [AlvoAjuda] na tela: o passo destaca aquela parte.
/// Sem alvo, o passo aparece no meio da tela (bom para a introdução).
@immutable
class PassoAjuda {
  const PassoAjuda({required this.titulo, required this.texto, this.alvo});
  final String titulo;
  final String texto;
  final String? alvo;
}

/// Marca uma parte da tela para a ajuda passo a passo poder destacá-la.
///
/// ```dart
/// AlvoAjuda(id: 'filtros', child: BarraDeFiltros(...))
/// ```
class AlvoAjuda extends StatelessWidget {
  const AlvoAjuda({super.key, required this.id, required this.child});
  final String id;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final escopo = EscopoAjuda.maybeOf(context);
    if (escopo == null) return child;
    return KeyedSubtree(key: escopo.chave(id), child: child);
  }
}

/// Guarda as partes marcadas da tela. A [TelaPadrao] já cria um.
class EscopoAjuda extends InheritedWidget {
  EscopoAjuda({super.key, required super.child, Map<String, GlobalKey>? chaves}) : _chaves = chaves ?? {};

  /// As chaves precisam durar enquanto a tela existir: se mudarem a cada
  /// reconstrução, as partes marcadas são montadas de novo (e o 3D reinicia).
  final Map<String, GlobalKey> _chaves;

  GlobalKey chave(String id) => _chaves.putIfAbsent(id, () => GlobalKey(debugLabel: 'ajuda:$id'));

  BuildContext? contextoDe(String id) => _chaves[id]?.currentContext;

  static EscopoAjuda? maybeOf(BuildContext context) => context.dependOnInheritedWidgetOfExactType<EscopoAjuda>();

  @override
  bool updateShouldNotify(EscopoAjuda oldWidget) => false;
}

/// Guarda as chaves da ajuda enquanto a tela existir.
class EscopoAjudaEstavel extends StatefulWidget {
  const EscopoAjudaEstavel({super.key, required this.child});
  final Widget child;

  @override
  State<EscopoAjudaEstavel> createState() => _EscopoAjudaEstavelState();
}

class _EscopoAjudaEstavelState extends State<EscopoAjudaEstavel> {
  final _chaves = <String, GlobalKey>{};

  @override
  Widget build(BuildContext context) => EscopoAjuda(chaves: _chaves, child: widget.child);
}

/// Abre o passo a passo: escurece a tela, recorta a parte do passo e mostra
/// o cartão com o texto e os botões Anterior / Próximo.
Future<void> mostrarPassoAPasso(BuildContext context, List<PassoAjuda> passos) async {
  if (passos.isEmpty) return;
  final escopo = EscopoAjuda.maybeOf(context);
  final overlay = Overlay.of(context, rootOverlay: true);
  late OverlayEntry entrada;
  entrada = OverlayEntry(
    builder: (_) => _PassoAPasso(passos: passos, escopo: escopo, aoFechar: () => entrada.remove()),
  );
  overlay.insert(entrada);
}

class _PassoAPasso extends StatefulWidget {
  const _PassoAPasso({required this.passos, required this.escopo, required this.aoFechar});
  final List<PassoAjuda> passos;
  final EscopoAjuda? escopo;
  final VoidCallback aoFechar;

  @override
  State<_PassoAPasso> createState() => _PassoAPassoState();
}

class _PassoAPassoState extends State<_PassoAPasso> {
  int _i = 0;
  Rect? _recorte;

  PassoAjuda get _passo => widget.passos[_i];
  bool get _ultimo => _i == widget.passos.length - 1;

  @override
  void initState() {
    super.initState();
    _irPara(0);
  }

  /// Rola até a parte do passo e mede onde ela ficou na tela.
  Future<void> _irPara(int i) async {
    setState(() {
      _i = i;
      _recorte = null;
    });
    final id = widget.passos[i].alvo;
    final ctx = id == null ? null : widget.escopo?.contextoDe(id);
    if (ctx == null || !ctx.mounted) return;
    await Scrollable.ensureVisible(ctx, alignment: .3, duration: const Duration(milliseconds: 280));
    if (!mounted || !ctx.mounted) return;
    final caixa = ctx.findRenderObject();
    if (caixa is! RenderBox || !caixa.hasSize) return;
    final topo = caixa.localToGlobal(Offset.zero);
    setState(() => _recorte = (topo & caixa.size).inflate(6));
  }

  @override
  Widget build(BuildContext context) {
    final tela = MediaQuery.sizeOf(context);
    const largura = 360.0;
    final r = _recorte;
    // cartão embaixo da parte destacada; se não couber, em cima; sem parte, no centro
    double? topo;
    double? baixo;
    double esquerda = (tela.width - largura) / 2;
    if (r != null) {
      esquerda = r.left.clamp(Espaco.g, tela.width - largura - Espaco.g);
      if (r.bottom + 220 < tela.height) {
        topo = r.bottom + Espaco.m;
      } else {
        baixo = tela.height - r.top + Espaco.m;
      }
    }
    final cartao = _CartaoPasso(
      passo: _passo,
      numero: _i + 1,
      total: widget.passos.length,
      ultimo: _ultimo,
      aoVoltar: _i == 0 ? null : () => _irPara(_i - 1),
      aoAvancar: _ultimo ? widget.aoFechar : () => _irPara(_i + 1),
      aoFechar: widget.aoFechar,
    );
    return Material(
      type: MaterialType.transparency,
      child: Stack(
        children: [
          Positioned.fill(
            child: GestureDetector(
              onTap: widget.aoFechar,
              child: CustomPaint(painter: _Sombra(r)),
            ),
          ),
          if (r == null)
            Center(
              child: SizedBox(width: largura, child: cartao),
            )
          else
            Positioned(left: esquerda, top: topo, bottom: baixo, width: largura, child: cartao),
        ],
      ),
    );
  }
}

class _CartaoPasso extends StatelessWidget {
  const _CartaoPasso({required this.passo, required this.numero, required this.total, required this.ultimo, required this.aoVoltar, required this.aoAvancar, required this.aoFechar});
  final PassoAjuda passo;
  final int numero;
  final int total;
  final bool ultimo;
  final VoidCallback? aoVoltar;
  final VoidCallback aoAvancar;
  final VoidCallback aoFechar;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final cor = Theme.of(context).colorScheme.primary;
    return Container(
      padding: const EdgeInsets.all(Espaco.gg),
      decoration: BoxDecoration(
        color: Cores.superficie,
        borderRadius: BorderRadius.circular(Raio.g),
        boxShadow: const [BoxShadow(color: Color(0x331B1F36), blurRadius: 30, offset: Offset(0, 12))],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                'Passo $numero de $total',
                style: t.bodySmall?.copyWith(color: cor, fontWeight: FontWeight.w700),
              ),
              const Spacer(),
              IconButton(tooltip: 'Fechar ajuda', visualDensity: VisualDensity.compact, onPressed: aoFechar, icon: const Icon(Icons.close_rounded, size: 20)),
            ],
          ),
          const SizedBox(height: Espaco.xs),
          Text(passo.titulo, style: t.titleLarge),
          const SizedBox(height: Espaco.p),
          Text(passo.texto, style: t.bodyMedium?.copyWith(color: Cores.textoSuave)),
          const SizedBox(height: Espaco.g),
          _Pontos(numero: numero, total: total, cor: cor),
          const SizedBox(height: Espaco.g),
          Row(
            children: [
              if (aoVoltar != null) TextButton(onPressed: aoVoltar, child: const Text('Anterior')),
              const Spacer(),
              FilledButton(onPressed: aoAvancar, child: Text(ultimo ? 'Entendi' : 'Próximo')),
            ],
          ),
        ],
      ),
    );
  }
}

class _Pontos extends StatelessWidget {
  const _Pontos({required this.numero, required this.total, required this.cor});
  final int numero;
  final int total;
  final Color cor;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      for (var i = 1; i <= total; i++)
        AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          margin: const EdgeInsets.only(right: 6),
          width: i == numero ? 20 : 7,
          height: 7,
          decoration: BoxDecoration(color: i == numero ? cor : Cores.borda, borderRadius: BorderRadius.circular(Raio.total)),
        ),
    ],
  );
}

/// Escurece a tela e deixa um "buraco" em volta da parte destacada.
class _Sombra extends CustomPainter {
  _Sombra(this.recorte);
  final Rect? recorte;

  @override
  void paint(Canvas canvas, Size size) {
    final tudo = Path()..addRect(Offset.zero & size);
    final r = recorte;
    final caminho = r == null ? tudo : Path.combine(PathOperation.difference, tudo, Path()..addRRect(RRect.fromRectAndRadius(r, const Radius.circular(Raio.m))));
    canvas.drawPath(caminho, Paint()..color = const Color(0x8C1B1F36));
    if (r != null) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(r, const Radius.circular(Raio.m)),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2
          ..color = Colors.white,
      );
    }
  }

  @override
  bool shouldRepaint(_Sombra old) => old.recorte != recorte;
}
