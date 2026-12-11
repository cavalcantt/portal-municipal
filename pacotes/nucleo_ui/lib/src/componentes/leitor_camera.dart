import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import 'modal.dart';

/// Abre a câmera, lê um QR ou código de barras e devolve o texto (ou nulo se
/// a pessoa fechou). Serve para plaqueta, placa, etiqueta e crachá.
Future<String?> lerCodigoComCamera(BuildContext context, {String titulo = 'Ler o código', String subtitulo = 'Aponte a câmera para o QR ou código de barras'}) {
  var lido = false;
  return mostrarModal<String>(
    context,
    titulo: titulo,
    subtitulo: subtitulo,
    conteudo: (ctx) => ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: SizedBox(
        height: 340,
        child: MobileScanner(
          onDetect: (cap) {
            final v = cap.barcodes.map((b) => b.rawValue).whereType<String>().firstOrNull;
            if (v == null || lido || !Navigator.of(ctx).canPop()) return;
            lido = true;
            Navigator.pop(ctx, v);
          },
          errorBuilder: (context, e) => const Center(
            child: Padding(
              padding: EdgeInsets.all(24),
              child: Text('Não deu para abrir a câmera. Digite o número.', textAlign: TextAlign.center),
            ),
          ),
        ),
      ),
    ),
  );
}
