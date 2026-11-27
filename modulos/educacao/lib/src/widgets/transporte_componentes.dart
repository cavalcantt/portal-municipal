import 'package:flutter/material.dart';
import 'package:nucleo_ui/nucleo_ui.dart';

import '../dominio/transporte.dart';

/// Cartão do Veículo / Rota inspirado no design Delivery CRM Dashboard.
class CartaoRotaTransporte extends StatelessWidget {
  const CartaoRotaTransporte({
    super.key,
    required this.rota,
    required this.selecionada,
    required this.aoTocar,
  });

  final RotaTransporte rota;
  final bool selecionada;
  final VoidCallback aoTocar;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final v = rota.veiculo;
    final taxa = rota.taxaOcupacao;

    return InkWell(
      onTap: aoTocar,
      borderRadius: BorderRadius.circular(Raio.m),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(Espaco.m),
        decoration: BoxDecoration(
          color: selecionada ? Cores.primariaSuave.withValues(alpha: 0.5) : Colors.white,
          borderRadius: BorderRadius.circular(Raio.m),
          border: Border.all(
            color: selecionada ? Cores.primaria : const Color(0xFFE2E8F0),
            width: selecionada ? 1.8 : 1,
          ),
          boxShadow: [
            BoxShadow(
              color: selecionada ? Cores.primaria.withValues(alpha: 0.12) : const Color(0x0A0F172A),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Linha superior: Código, Ícone e Status
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: v.status.cor.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(v.status.icone, size: 18, color: v.status.cor),
                ),
                const SizedBox(width: Espaco.p),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Wrap(
                        spacing: 6,
                        runSpacing: 4,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Text(rota.codigo, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13, color: Cores.primaria)),
                          if (rota.zonaRural)
                            const Etiqueta('Rural', cor: Cores.alerta)
                          else
                            const Etiqueta('Urbana', cor: Cores.info),
                        ],
                      ),
                      Text(rota.nome, style: t.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
                    ],
                  ),
                ),
                // Badge de Status Operacional
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: v.status.corFundo,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: v.status.cor.withValues(alpha: 0.3)),
                  ),
                  child: Text(
                    v.status.rotulo,
                    style: TextStyle(fontWeight: FontWeight.w700, fontSize: 11, color: v.status.cor),
                  ),
                ),
              ],
            ),
            const SizedBox(height: Espaco.m),

            // Informações do Veículo e Equipe
            Wrap(
              spacing: Espaco.p,
              runSpacing: 4,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.person_pin_rounded, size: 16, color: Cores.textoSuave),
                    const SizedBox(width: 4),
                    Flexible(child: Text('Motorista: ${v.motorista}', style: t.bodySmall?.copyWith(fontSize: 11.5))),
                  ],
                ),
                Text('${v.prefixo} (${v.placa})', style: const TextStyle(fontFamily: 'monospace', fontWeight: FontWeight.w700, fontSize: 11, color: Color(0xFF475569))),
              ],
            ),
            const SizedBox(height: Espaco.p),

            // Barra de Lotação Visual (%)
            Row(
              children: [
                Expanded(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: LinearProgressIndicator(
                      value: taxa,
                      minHeight: 8,
                      backgroundColor: const Color(0xFFE2E8F0),
                      valueColor: AlwaysStoppedAnimation<Color>(
                        taxa >= 0.95 ? Cores.perigo : (taxa >= 0.8 ? Cores.alerta : Cores.sucesso),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: Espaco.p),
                Text(
                  '${rota.alunosEmbarcados}/${v.capacidade} assentos',
                  style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 11, color: Color(0xFF334155)),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Linha do Tempo das Paradas da Rota (Itinerário em Split View).
class TimelineParadasTransporte extends StatelessWidget {
  const TimelineParadasTransporte({super.key, required this.rota});
  final RotaTransporte rota;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.all(Espaco.m),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(Raio.m),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Icon(Icons.alt_route_rounded, color: Cores.primaria, size: 20),
              const SizedBox(width: Espaco.p),
              Text('Itinerário & Pontos de Parada (${rota.paradas.length})', style: t.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
              const Spacer(),
              Etiqueta('${rota.totalAlunosEsperados} alunos', cor: Cores.primaria),
            ],
          ),
          const Divider(height: Espaco.g),
          for (var i = 0; i < rota.paradas.length; i++) ...[
            _ItemPontoTimeline(
              ponto: rota.paradas[i],
              ultimo: i == rota.paradas.length - 1,
            ),
          ],
        ],
      ),
    );
  }
}

class _ItemPontoTimeline extends StatelessWidget {
  const _ItemPontoTimeline({required this.ponto, required this.ultimo});
  final PontoParada ponto;
  final bool ultimo;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Coluna do marcador visual e linha conectora
        Column(
          children: [
            Container(
              width: 22,
              height: 22,
              decoration: BoxDecoration(
                color: ultimo ? Cores.sucesso : Cores.primaria,
                shape: BoxShape.circle,
              ),
              child: Center(
                child: ultimo
                    ? const Icon(Icons.school_rounded, color: Colors.white, size: 12)
                    : Text('${ponto.ordem}', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 11)),
              ),
            ),
            if (!ultimo) Container(width: 2, height: 42, color: const Color(0xFFCBD5E1)),
          ],
        ),
        const SizedBox(width: Espaco.m),
        // Conteúdo da Parada
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(ponto.horario, style: const TextStyle(fontFamily: 'monospace', fontWeight: FontWeight.w800, fontSize: 12, color: Cores.primaria)),
                  const SizedBox(width: 8),
                  Expanded(child: Text(ponto.nome, style: t.labelLarge?.copyWith(fontWeight: FontWeight.w700, fontSize: 12.5))),
                  if (ponto.alunosNoPonto > 0)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                      decoration: BoxDecoration(color: const Color(0xFFF1F5F9), borderRadius: BorderRadius.circular(6)),
                      child: Text('+${ponto.alunosNoPonto} alunos', style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 10, color: Color(0xFF475569))),
                    ),
                ],
              ),
              const SizedBox(height: 2),
              Text(ponto.endereco, style: t.bodySmall?.copyWith(fontSize: 11, color: Cores.textoSuave)),
              const SizedBox(height: 12),
            ],
          ),
        ),
      ],
    );
  }
}
