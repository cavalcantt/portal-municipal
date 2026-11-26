import 'package:flutter/material.dart';

import '../tema/tokens.dart';

/// Cor temática da pasta 3D de documentos.
enum CorPasta3D {
  amarela(Color(0xFFFFB300), Color(0xFFFFD54F), Color(0xFFFF8F00)),
  azul(Color(0xFF1E88E5), Color(0xFF64B5F6), Color(0xFF1565C0)),
  roxa(Color(0xFF8E24AA), Color(0xFFBA68C8), Color(0xFF6A1B9A)),
  verde(Color(0xFF2E7D32), Color(0xFF81C784), Color(0xFF1B5E20));

  const CorPasta3D(this.principal, this.clara, this.escura);
  final Color principal;
  final Color clara;
  final Color escura;
}

/// Widget visual de Pasta 3D estilizada em argila ("clay") com documentos saindo.
/// Utiliza imagem renderizada 3D quando disponível ou pintor isométrico de alta fidelidade.
class IconePasta3D extends StatelessWidget {
  const IconePasta3D({
    super.key,
    this.tamanho = 56,
    this.cor = CorPasta3D.amarela,
  });

  final double tamanho;
  final CorPasta3D cor;

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: tamanho,
      child: Image.asset(
        'assets/3d/pasta_3d.png',
        fit: BoxFit.contain,
        errorBuilder: (_, _, _) => CustomPaint(
          size: Size.square(tamanho),
          painter: _PintorPasta3DIso(cor: cor),
        ),
      ),
    );
  }
}

/// Pintor isométrico 3D com luz, sombra e folhas de papel projetadas.
class _PintorPasta3DIso extends CustomPainter {
  const _PintorPasta3DIso({required this.cor});
  final CorPasta3D cor;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Sombra de contato suave
    final sombra = Rect.fromCenter(
      center: Offset(w * 0.5, h * 0.92),
      width: w * 0.8,
      height: h * 0.16,
    );
    canvas.drawOval(
      sombra,
      Paint()
        ..color = Colors.black.withValues(alpha: 0.18)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6),
    );

    // Aba traseira da pasta (mais escura)
    final abaTraseira = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.12, h * 0.22, w * 0.76, h * 0.62),
      const Radius.circular(8),
    );
    canvas.drawRRect(
      abaTraseira,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [cor.clara, cor.escura],
        ).createShader(abaTraseira.outerRect),
    );

    // Orelha superior da pasta (tab)
    final tab = Path()
      ..moveTo(w * 0.12, h * 0.28)
      ..lineTo(w * 0.12, h * 0.18)
      ..quadraticBezierTo(w * 0.13, h * 0.14, w * 0.18, h * 0.14)
      ..lineTo(w * 0.42, h * 0.14)
      ..quadraticBezierTo(w * 0.48, h * 0.14, w * 0.52, h * 0.22)
      ..close();
    canvas.drawPath(
      tab,
      Paint()..color = cor.escura,
    );

    // Folhas de papel brancas dentro da pasta
    final papel2 = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.20, h * 0.12, w * 0.60, h * 0.50),
      const Radius.circular(5),
    );
    canvas.drawRRect(
      papel2,
      Paint()..color = const Color(0xFFF1F3F5),
    );

    final papel1 = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.24, h * 0.08, w * 0.54, h * 0.52),
      const Radius.circular(5),
    );
    canvas.drawRRect(
      papel1,
      Paint()..color = Colors.white,
    );

    // Linhas simuladas de texto no documento frontal
    final linhaPaint = Paint()..color = const Color(0xFFCED4DA)..strokeWidth = 2..strokeCap = StrokeCap.round;
    canvas.drawLine(Offset(w * 0.30, h * 0.16), Offset(w * 0.68, h * 0.16), linhaPaint);
    canvas.drawLine(Offset(w * 0.30, h * 0.22), Offset(w * 0.62, h * 0.22), linhaPaint);
    canvas.drawLine(Offset(w * 0.30, h * 0.28), Offset(w * 0.54, h * 0.28), linhaPaint);

    // Aba frontal da pasta (inclinada para frente em perspectiva)
    final abaFrontal = Path()
      ..moveTo(w * 0.08, h * 0.40)
      ..lineTo(w * 0.88, h * 0.36)
      ..lineTo(w * 0.92, h * 0.84)
      ..quadraticBezierTo(w * 0.90, h * 0.88, w * 0.84, h * 0.88)
      ..lineTo(w * 0.14, h * 0.88)
      ..quadraticBezierTo(w * 0.08, h * 0.88, w * 0.06, h * 0.84)
      ..close();

    canvas.drawPath(
      abaFrontal,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [cor.clara, cor.principal],
        ).createShader(Rect.fromLTWH(w * 0.06, h * 0.36, w * 0.86, h * 0.52)),
    );

    // Brilho superior na borda da aba frontal
    canvas.drawLine(
      Offset(w * 0.10, h * 0.40),
      Offset(w * 0.86, h * 0.36),
      Paint()
        ..color = Colors.white.withValues(alpha: 0.55)
        ..strokeWidth = 2
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(_PintorPasta3DIso old) => old.cor != cor;
}

/// Cartão interativo representando uma pasta de documentos com visual 3D.
class CartaoPasta3D extends StatelessWidget {
  const CartaoPasta3D({
    super.key,
    required this.titulo,
    required this.quantidade,
    required this.descricao,
    required this.selecionada,
    required this.aoTocar,
    this.cor = CorPasta3D.amarela,
    this.etiquetaDestaque,
  });

  final String titulo;
  final int quantidade;
  final String descricao;
  final bool selecionada;
  final VoidCallback aoTocar;
  final CorPasta3D cor;
  final String? etiquetaDestaque;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: aoTocar,
        borderRadius: BorderRadius.circular(Raio.m),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOutCubic,
          transform: Matrix4.translationValues(0, selecionada ? -5.0 : 0.0, 0),
          padding: const EdgeInsets.symmetric(horizontal: Espaco.m, vertical: Espaco.p),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(Raio.m),
            border: Border.all(
              color: selecionada ? cor.principal : Cores.borda,
              width: selecionada ? 2 : 1,
            ),
            boxShadow: selecionada
                ? [
                    BoxShadow(
                      color: cor.principal.withValues(alpha: 0.32),
                      blurRadius: 14,
                      offset: const Offset(0, 7),
                      spreadRadius: 1,
                    ),
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.06),
                      blurRadius: 4,
                      offset: const Offset(0, 2),
                    ),
                  ]
                : Sombras.leve,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  IconePasta3D(tamanho: 34, cor: cor),
                  const Spacer(),
                  if (selecionada) ...[
                    AnimatedScale(
                      scale: selecionada ? 1.0 : 0.0,
                      duration: const Duration(milliseconds: 200),
                      curve: Curves.elasticOut,
                      child: Container(
                        width: 18,
                        height: 18,
                        decoration: BoxDecoration(
                          color: cor.principal,
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: cor.principal.withValues(alpha: 0.4),
                              blurRadius: 4,
                              offset: const Offset(0, 1),
                            ),
                          ],
                        ),
                        child: const Icon(
                          Icons.check_rounded,
                          color: Colors.white,
                          size: 13,
                        ),
                      ),
                    ),
                    const SizedBox(width: Espaco.xs),
                  ],
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2.5),
                    decoration: BoxDecoration(
                      color: selecionada ? cor.principal.withValues(alpha: 0.12) : Cores.fundo,
                      borderRadius: BorderRadius.circular(Raio.p),
                    ),
                    child: Text(
                      etiquetaDestaque ?? '$quantidade doc${quantidade != 1 ? 's' : ''}',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        color: selecionada ? cor.escura : Cores.textoFraco,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: Espaco.xs),
              Text(
                titulo,
                style: t.titleSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                  fontSize: 12.5,
                  color: selecionada ? cor.escura : Cores.texto,
                ),
                maxLines: 1,
              ),
              Text(
                descricao,
                style: t.bodySmall?.copyWith(color: Cores.textoFraco, fontSize: 10.5),
                maxLines: 1,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
