import 'package:flutter/material.dart';

import '../tema/tokens.dart';

/// Modelo de dados para aba de fichário estilo pasta física.
class ItemAbaPasta {
  const ItemAbaPasta({
    required this.titulo,
    required this.quantidade,
    this.icone,
    this.badge,
    this.cor,
  });

  final String titulo;
  final int quantidade;
  final Widget? icone;
  final String? badge;
  final Color? cor;
}

/// Barra de abas estilo Fichário / Orelhas de Pasta com cantos arredondados ("WITH ROUND CORNERS").
/// Inspirado nas pastas físicas e divisórias de arquivo de fichário.
/// A aba ativa conecta-se diretamente com o contêiner inferior sem linha de corte.
class AbasPastaFichario extends StatelessWidget {
  const AbasPastaFichario({
    super.key,
    required this.itens,
    required this.indiceSelecionado,
    required this.aoSelecionar,
    this.corFundoAtivo = Colors.white,
    this.corLinhaBase = const Color(0xFFE2E8F0),
    this.alturaAba = 42,
  });

  final List<ItemAbaPasta> itens;
  final int indiceSelecionado;
  final ValueChanged<int> aoSelecionar;
  final Color corFundoAtivo;
  final Color corLinhaBase;
  final double alturaAba;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: alturaAba,
      child: Stack(
        alignment: Alignment.bottomLeft,
        children: [
          // Linha de base contínua do fichário
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: Container(
              height: 1.5,
              color: corLinhaBase,
            ),
          ),
          // Lista horizontal de abas de pasta
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: List.generate(itens.length, (index) {
                final item = itens[index];
                final ativa = index == indiceSelecionado;
                return _OrelhaPastaItem(
                  item: item,
                  ativa: ativa,
                  altura: alturaAba,
                  corFundoAtivo: corFundoAtivo,
                  corLinhaBase: corLinhaBase,
                  aoTocar: () => aoSelecionar(index),
                );
              }),
            ),
          ),
        ],
      ),
    );
  }
}

class _OrelhaPastaItem extends StatelessWidget {
  const _OrelhaPastaItem({
    required this.item,
    required this.ativa,
    required this.altura,
    required this.corFundoAtivo,
    required this.corLinhaBase,
    required this.aoTocar,
  });

  final ItemAbaPasta item;
  final bool ativa;
  final double altura;
  final Color corFundoAtivo;
  final Color corLinhaBase;
  final VoidCallback aoTocar;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final corAcento = item.cor ?? Cores.primaria;

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: aoTocar,
        behavior: HitTestBehavior.opaque,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOutCubic,
          margin: const EdgeInsets.only(right: 4),
          child: CustomPaint(
            painter: _PintorOrelhaPasta(
              ativa: ativa,
              corFundoAtivo: corFundoAtivo,
              corLinhaBase: corLinhaBase,
              corAcento: corAcento,
            ),
            child: Container(
              height: ativa ? altura : altura - 4,
              padding: const EdgeInsets.symmetric(horizontal: 13),
              alignment: Alignment.center,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (item.icone != null) ...[
                    item.icone!,
                    const SizedBox(width: 6),
                  ],
                  Text(
                    item.titulo,
                    style: t.labelLarge?.copyWith(
                      fontWeight: ativa ? FontWeight.w700 : FontWeight.w600,
                      fontSize: 12.5,
                      color: ativa ? Cores.texto : Cores.textoSuave,
                    ),
                  ),
                  const SizedBox(width: 6),
                  // Badge com contagem
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: ativa ? corAcento.withValues(alpha: 0.15) : const Color(0xFFE2E8F0),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      '${item.quantidade}',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: ativa ? corAcento : Cores.textoFraco,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Pintor que desenha a orelha trapezoidal de fichário com cantos superiores e inferiores arredondados ("WITH ROUND CORNERS").
class _PintorOrelhaPasta extends CustomPainter {
  const _PintorOrelhaPasta({
    required this.ativa,
    required this.corFundoAtivo,
    required this.corLinhaBase,
    required this.corAcento,
  });

  final bool ativa;
  final Color corFundoAtivo;
  final Color corLinhaBase;
  final Color corAcento;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    const slant = 10.0;
    const radius = 8.0;

    final path = Path();

    // Começa na base esquerda
    path.moveTo(0, h);

    // Curva de saída da base esquerda
    path.quadraticBezierTo(slant * 0.4, h - 2, slant * 0.6, h - 6);

    // Subida inclinada à esquerda até o canto superior esquerdo arredondado
    path.lineTo(slant + 2, radius + 2);
    path.quadraticBezierTo(slant + 4, 0, slant + radius + 4, 0);

    // Topo plano da aba
    path.lineTo(w - slant - radius - 4, 0);

    // Canto superior direito arredondado
    path.quadraticBezierTo(w - slant - 4, 0, w - slant - 2, radius + 2);

    // Descida inclinada à direita
    path.lineTo(w - slant * 0.6, h - 6);
    path.quadraticBezierTo(w - slant * 0.4, h - 2, w, h);

    if (ativa) {
      // Aba ativa: preenchimento sólido conectando ao corpo sem linha inferior
      final fillPaint = Paint()
        ..color = corFundoAtivo
        ..style = PaintingStyle.fill;
      canvas.drawPath(path, fillPaint);

      // Traço suave da borda externa
      final borderPaint = Paint()
        ..color = corLinhaBase
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5;

      // Desenha contorno apenas nos lados e topo (não na base)
      final borderPath = Path()
        ..moveTo(0, h)
        ..quadraticBezierTo(slant * 0.4, h - 2, slant * 0.6, h - 6)
        ..lineTo(slant + 2, radius + 2)
        ..quadraticBezierTo(slant + 4, 0, slant + radius + 4, 0)
        ..lineTo(w - slant - radius - 4, 0)
        ..quadraticBezierTo(w - slant - 4, 0, w - slant - 2, radius + 2)
        ..lineTo(w - slant * 0.6, h - 6)
        ..quadraticBezierTo(w - slant * 0.4, h - 2, w, h);
      canvas.drawPath(borderPath, borderPaint);

      // Pequena linha de acento colorido no topo da aba ativa para reforçar a identidade da pasta
      final acentoPath = Path()
        ..moveTo(slant + radius + 4, 1.5)
        ..lineTo(w - slant - radius - 4, 1.5);
      final acentoPaint = Paint()
        ..color = corAcento
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5
        ..strokeCap = StrokeCap.round;
      canvas.drawPath(acentoPath, acentoPaint);
    } else {
      // Aba inativa: fundo acinzentado suave com borda completa
      final fillPaint = Paint()
        ..color = const Color(0xFFF1F5F9)
        ..style = PaintingStyle.fill;
      canvas.drawPath(path, fillPaint);

      final borderPaint = Paint()
        ..color = corLinhaBase
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2;
      canvas.drawPath(path, borderPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _PintorOrelhaPasta oldDelegate) {
    return oldDelegate.ativa != ativa ||
        oldDelegate.corFundoAtivo != corFundoAtivo ||
        oldDelegate.corLinhaBase != corLinhaBase ||
        oldDelegate.corAcento != corAcento;
  }
}
