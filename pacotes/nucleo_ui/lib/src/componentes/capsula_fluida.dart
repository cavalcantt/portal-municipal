import 'package:flutter/material.dart';

import '../tema/tokens.dart';

/// Item configurável do seletor em cápsula fluida.
@immutable
class ItemCapsula<T> {
  const ItemCapsula({
    required this.valor,
    required this.rotulo,
    this.icone,
    this.badge,
    this.corBadge,
  });

  final T valor;
  final String rotulo;
  final IconData? icone;
  final String? badge;
  final Color? corBadge;
}

/// Seletor em cápsula flutuante 3D ("Fluid Capsule Navigator").
///
/// Substitui os seletores planos convencionais por uma cápsula tátil com
/// indicador deslizante animado com física elástica (spring motion),
/// sombras com profundidade 3D e micro-interações de escala nos ícones.
class SeletorCapsulaFluida<T> extends StatelessWidget {
  const SeletorCapsulaFluida({
    super.key,
    required this.itens,
    required this.valorSelecionado,
    required this.aoMudar,
    this.altura = 44.0,
    this.corDestaque,
    this.larguraTotal,
    this.proporcional = false,
  });

  final List<ItemCapsula<T>> itens;
  final T valorSelecionado;
  final ValueChanged<T> aoMudar;
  final double altura;
  final Color? corDestaque;
  final double? larguraTotal;
  final bool proporcional;

  @override
  Widget build(BuildContext context) {
    final indiceAtivo = itens.indexWhere((it) => it.valor == valorSelecionado).clamp(0, itens.length - 1);

    return LayoutBuilder(
      builder: (context, constraints) {
        final totalWidth = larguraTotal ?? (constraints.hasBoundedWidth ? constraints.maxWidth : itens.length * 168.0);
        final pesos = [
          for (final it in itens)
            proporcional
                ? (it.rotulo.length + (it.icone != null ? 5 : 2) + (it.badge != null ? 4 : 0)).toDouble()
                : 1.0,
        ];
        final somaPesos = pesos.fold(0.0, (a, b) => a + b).clamp(1.0, double.infinity);
        final larguras = [for (final p in pesos) ((totalWidth - 8) * p / somaPesos)];
        var esquerdaAtiva = 0.0;
        for (var i = 0; i < indiceAtivo; i++) {
          esquerdaAtiva += larguras[i];
        }
        final larguraPilula = larguras.isEmpty ? 0.0 : larguras[indiceAtivo];

        return Container(
          width: totalWidth,
          height: altura,
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: Cores.fundo,
            borderRadius: BorderRadius.circular(altura / 2),
            border: Border.all(color: Cores.borda, width: 1.2),
            boxShadow: const [
              BoxShadow(color: Color(0x0A0F172A), blurRadius: 4, offset: Offset(0, 1)),
            ],
          ),
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              // 1. Pílula ativa flutuante 3D que desliza com curva elástica
              AnimatedPositioned(
                duration: const Duration(milliseconds: 300),
                curve: Curves.easeOutBack,
                left: esquerdaAtiva,
                top: 0,
                bottom: 0,
                width: larguraPilula,
                child: Container(
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Colors.white, Color(0xFFF8FAFF)],
                    ),
                    borderRadius: BorderRadius.circular((altura - 8) / 2),
                    border: Border.all(color: Colors.white, width: 1.4),
                    boxShadow: Sombras.flutuante(corDestaque ?? Theme.of(context).colorScheme.primary),
                  ),
                ),
              ),

              // 2. Linha com os itens clicáveis e ajuste proporcional sem truncar rótulos
              Row(
                children: [
                  for (final (idx, item) in itens.indexed)
                    Expanded(
                      flex: (pesos[idx] * 100).round().clamp(1, 10000),
                      child: _ItemCapsulaBtn<T>(
                        item: item,
                        ativo: idx == indiceAtivo,
                        corDestaque: corDestaque ?? Theme.of(context).colorScheme.primary,
                        ajustarEscala: proporcional,
                        aoTocar: () => aoMudar(item.valor),
                      ),
                    ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}

class _ItemCapsulaBtn<T> extends StatefulWidget {
  const _ItemCapsulaBtn({
    required this.item,
    required this.ativo,
    required this.corDestaque,
    required this.ajustarEscala,
    required this.aoTocar,
  });

  final ItemCapsula<T> item;
  final bool ativo;
  final Color corDestaque;
  final bool ajustarEscala;
  final VoidCallback aoTocar;

  @override
  State<_ItemCapsulaBtn<T>> createState() => _ItemCapsulaBtnState<T>();
}

class _ItemCapsulaBtnState<T> extends State<_ItemCapsulaBtn<T>> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    final corTexto = widget.ativo
        ? widget.corDestaque
        : (_hover ? Cores.texto : Cores.textoSuave);
    final conteudo = Padding(
      padding: const EdgeInsets.symmetric(horizontal: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (widget.item.icone != null) ...[
            Icon(widget.item.icone, size: 15, color: corTexto),
            const SizedBox(width: 5),
          ],
          Text(
            widget.item.rotulo,
            style: TextStyle(
              fontSize: 12.2,
              fontWeight: widget.ativo ? FontWeight.w700 : FontWeight.w600,
              color: corTexto,
            ),
            maxLines: 1,
          ),
          if (widget.item.badge != null) ...[
            const SizedBox(width: 5),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1.5),
              decoration: BoxDecoration(
                color: (widget.item.corBadge ?? widget.corDestaque).withValues(alpha: widget.ativo ? 0.15 : 0.09),
                borderRadius: BorderRadius.circular(Raio.p),
              ),
              child: Text(
                widget.item.badge!,
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  color: widget.item.corBadge ?? widget.corDestaque,
                ),
              ),
            ),
          ],
        ],
      ),
    );
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() => _hover = false),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: widget.aoTocar,
        child: AnimatedScale(
          duration: const Duration(milliseconds: 180),
          scale: widget.ativo ? 1.02 : (_hover ? 1.0 : 0.98),
          child: Center(
            child: FittedBox(fit: BoxFit.scaleDown, child: conteudo),
          ),
        ),
      ),
    );
  }
}
