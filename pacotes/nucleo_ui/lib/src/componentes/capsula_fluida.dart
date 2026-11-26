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
    this.corDestaque = Cores.primaria,
    this.larguraTotal,
  });

  final List<ItemCapsula<T>> itens;
  final T valorSelecionado;
  final ValueChanged<T> aoMudar;
  final double altura;
  final Color corDestaque;
  final double? larguraTotal;

  @override
  Widget build(BuildContext context) {
    final indiceAtivo = itens.indexWhere((it) => it.valor == valorSelecionado).clamp(0, itens.length - 1);

    return LayoutBuilder(
      builder: (context, constraints) {
        final totalWidth = larguraTotal ?? (constraints.hasBoundedWidth ? constraints.maxWidth : itens.length * 168.0);
        final count = itens.isEmpty ? 1 : itens.length;
        final larguraPilula = (totalWidth - 8) / count;

        return Container(
          width: totalWidth,
          height: altura,
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: const Color(0xFFF1F3F8),
            borderRadius: BorderRadius.circular(altura / 2),
            border: Border.all(color: const Color(0xFFE2E6EF), width: 1.2),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.03),
                blurRadius: 4,
                offset: const Offset(0, 1),
              ),
            ],
          ),
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              // 1. Pílula ativa flutuante 3D que desliza com curva elástica
              AnimatedPositioned(
                duration: const Duration(milliseconds: 320),
                curve: Curves.easeOutBack,
                left: indiceAtivo * larguraPilula,
                top: 0,
                bottom: 0,
                width: larguraPilula,
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular((altura - 8) / 2),
                    border: Border.all(
                      color: Colors.white,
                      width: 1.5,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: corDestaque.withValues(alpha: 0.22),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                        spreadRadius: 0.5,
                      ),
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.06),
                        blurRadius: 3,
                        offset: const Offset(0, 1),
                      ),
                    ],
                  ),
                ),
              ),

              // 2. Linha com os itens clicáveis e texto animado
              Row(
                children: [
                  for (final (idx, item) in itens.indexed)
                    Expanded(
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () => aoMudar(item.valor),
                        child: AnimatedScale(
                          duration: const Duration(milliseconds: 200),
                          scale: idx == indiceAtivo ? 1.03 : 0.98,
                          child: Center(
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                if (item.icone != null) ...[
                                  Icon(
                                    item.icone,
                                    size: 16,
                                    color: idx == indiceAtivo ? corDestaque : const Color(0xFF6B7280),
                                  ),
                                  const SizedBox(width: 6),
                                ],
                                Flexible(
                                  child: Text(
                                    item.rotulo,
                                    style: TextStyle(
                                      fontSize: 12.5,
                                      fontWeight: idx == indiceAtivo ? FontWeight.w700 : FontWeight.w500,
                                      color: idx == indiceAtivo ? corDestaque : const Color(0xFF4B5563),
                                    ),
                                    maxLines: 1,
                                  ),
                                ),
                                if (item.badge != null) ...[
                                  const SizedBox(width: 5),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1.5),
                                    decoration: BoxDecoration(
                                      color: (item.corBadge ?? corDestaque).withValues(alpha: idx == indiceAtivo ? 0.15 : 0.08),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Text(
                                      item.badge!,
                                      style: TextStyle(
                                        fontSize: 10,
                                        fontWeight: FontWeight.w700,
                                        color: item.corBadge ?? corDestaque,
                                      ),
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ),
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
