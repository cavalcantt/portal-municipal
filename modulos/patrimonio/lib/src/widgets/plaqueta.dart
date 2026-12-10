import 'package:flutter/material.dart';
import 'package:nucleo_ui/nucleo_ui.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../dados/providers.dart';
import '../dominio/bem.dart';

/// A plaqueta que vai colada no bem: nome da empresa, número grande e o QR
/// que abre a ficha do bem no celular.
class Plaqueta extends StatelessWidget {
  const Plaqueta({super.key, required this.bem, required this.organizacao, this.largura = 260});

  final Bem bem;
  final String organizacao;
  final double largura;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final link = RegrasPatrimonio.link(urlPlaquetas, bem.numero);
    return Container(
      width: largura,
      padding: const EdgeInsets.all(Espaco.g),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(Raio.m), boxShadow: Sombras.leve),
      child: Row(
        children: [
          QrImageView(data: link, size: largura * .36, padding: EdgeInsets.zero),
          const SizedBox(width: Espaco.m),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(organizacao.toUpperCase(), style: t.labelSmall?.copyWith(color: Cores.textoSuave, letterSpacing: .8, fontWeight: FontWeight.w700)),
                const SizedBox(height: Espaco.xs),
                Text('PATRIMÔNIO', style: t.labelSmall?.copyWith(color: Cores.textoFraco, letterSpacing: .8)),
                Text(bem.numero, style: t.titleLarge?.copyWith(fontWeight: FontWeight.w800, letterSpacing: .5)),
                const SizedBox(height: Espaco.xs),
                Text(bem.descricao, style: t.bodySmall?.copyWith(color: Cores.textoSuave)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
