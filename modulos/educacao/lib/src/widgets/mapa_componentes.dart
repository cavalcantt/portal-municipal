import 'package:flutter/material.dart';
import 'package:nucleo_ui/nucleo_ui.dart';

import '../dominio/mapa.dart';
import '../dominio/modelos.dart';

/// Marcador estilizado da escola no mapa com ícone, nome e badge da camada ativa.
class MarcadorEscolaMapa extends StatelessWidget {
  const MarcadorEscolaMapa({
    super.key,
    required this.ponto,
    required this.ativa,
    required this.camada,
  });

  final PontoEscolaMapa ponto;
  final bool ativa;
  final CamadaMapaRede camada;

  @override
  Widget build(BuildContext context) {
    final cor = switch (camada) {
      CamadaMapaRede.evasao => ponto.riscoEvasaoQtd > 0 ? const Color(0xFFDC2626) : const Color(0xFF16A34A),
      CamadaMapaRede.vagas => ponto.pedidosVagaQtd > 0 ? const Color(0xFFD97706) : const Color(0xFF2563EB),
      _ => Cores.primaria,
    };

    final infoBadge = switch (camada) {
      CamadaMapaRede.evasao => '${ponto.riscoEvasaoQtd}',
      CamadaMapaRede.vagas => '${ponto.pedidosVagaQtd}',
      CamadaMapaRede.transporte => '${ponto.transporteQtd}',
      _ => '${ponto.totalAlunos}',
    };

    return Material(
      color: Colors.transparent,
      elevation: ativa ? 8 : 4,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: ativa ? cor : const Color(0xFFCBD5E1), width: ativa ? 2 : 1),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 22,
              height: 22,
              decoration: BoxDecoration(
                color: cor.withValues(alpha: 0.15),
                shape: BoxShape.circle,
              ),
              child: Icon(
                ponto.escola.tipo == TipoEscola.creche ? Icons.child_friendly_rounded : Icons.school_rounded,
                size: 13,
                color: cor,
              ),
            ),
            const SizedBox(width: 5),
            Flexible(
              child: Text(
                ponto.escola.nome.split(' ').first,
                style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 11),
              ),
            ),
            const SizedBox(width: 4),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
              decoration: BoxDecoration(
                color: cor,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                infoBadge,
                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 10),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Botão circular flutuante para controle de zoom do mapa.
class BotaoZoomMapa extends StatelessWidget {
  const BotaoZoomMapa({super.key, required this.icone, required this.aoClicar});
  final IconData icone;
  final VoidCallback aoClicar;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      shape: const CircleBorder(),
      elevation: 3,
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: aoClicar,
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: Icon(icone, size: 20, color: const Color(0xFF0F172A)),
        ),
      ),
    );
  }
}

/// Métrica numérica da escola no painel de inspeção territorial.
class MetricaEscolaMapa extends StatelessWidget {
  const MetricaEscolaMapa({
    super.key,
    required this.rotulo,
    required this.valor,
    required this.icone,
    this.cor,
  });

  final String rotulo;
  final String valor;
  final IconData icone;
  final Color? cor;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icone, size: 16, color: cor ?? Cores.textoSuave),
            const SizedBox(width: 4),
            Text(valor, style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15, color: cor ?? Cores.texto)),
          ],
        ),
        const SizedBox(height: 2),
        Text(rotulo, style: const TextStyle(fontSize: 11, color: Cores.textoSuave)),
      ],
    );
  }
}
