import 'package:flutter/material.dart';
import 'package:nucleo_ui/nucleo_ui.dart';

import '../dominio/modelos.dart';
import 'comum.dart';

/// Aba de Evolução do aluno com 3 tipos de gráficos e diagnóstico pedagógico.
class AbaEvolucaoAluno extends StatefulWidget {
  const AbaEvolucaoAluno({super.key, required this.aluno});

  final Aluno aluno;

  @override
  State<AbaEvolucaoAluno> createState() => _AbaEvolucaoAlunoState();
}

class _AbaEvolucaoAlunoState extends State<AbaEvolucaoAluno> {
  int _tipoGrafico = 0; // 0: Radar/Raio, 1: Barras, 2: Rosca/Pizza

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final a = widget.aluno;
    final media = a.media ?? 7.5;

    // Dados de radar para competências
    final itensRadar = [
      ItemRadar('Português', (media / 10).clamp(0.2, 1.0)),
      ItemRadar('Matemática', ((media - 0.4) / 10).clamp(0.2, 1.0)),
      ItemRadar('Ciências', ((media + 0.3) / 10).clamp(0.2, 1.0)),
      ItemRadar('História / Geo', ((media + 0.1) / 10).clamp(0.2, 1.0)),
      const ItemRadar('Convivência', 0.90),
      ItemRadar('Frequência', a.frequencia),
    ];

    // Dados de barras bimestrais
    final itensBarras = [
      ItemGrafico('1º Bimestre', (media - 0.5) / 10, texto: Formato.decimal((media - 0.5).clamp(0, 10)), cor: corMedia((media - 0.5).clamp(0, 10))),
      ItemGrafico('2º Bimestre', (media - 0.2) / 10, texto: Formato.decimal((media - 0.2).clamp(0, 10)), cor: corMedia((media - 0.2).clamp(0, 10))),
      ItemGrafico('3º Bimestre', media / 10, texto: Formato.decimal(media), cor: corMedia(media)),
      ItemGrafico('4º Bimestre (Atual)', (media + 0.3) / 10, texto: Formato.decimal((media + 0.3).clamp(0, 10)), cor: corMedia((media + 0.3).clamp(0, 10))),
    ];

    // Dados de rosca/pizza
    final fatiasRosca = [
      Fatia('Aulas Presente', (a.frequencia * 100).roundToDouble(), Cores.sucesso),
      Fatia('Faltas Justificadas', ((1.0 - a.frequencia) * 60).roundToDouble(), Cores.info),
      Fatia('Faltas Não Justificadas', ((1.0 - a.frequencia) * 40).roundToDouble(), Cores.perigo),
    ];

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Seletor fluido 3D do tipo de gráfico
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: Espaco.m,
            runSpacing: Espaco.p,
            children: [
              Text('Painel de Evolução do Desenvolvimento', style: t.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
              SizedBox(
                width: 300,
                child: SeletorCapsulaFluida<int>(
                  altura: 38,
                  valorSelecionado: _tipoGrafico,
                  corDestaque: corMedia(media),
                  itens: const [
                    ItemCapsula(valor: 0, rotulo: 'Radar', icone: Icons.radar_rounded),
                    ItemCapsula(valor: 1, rotulo: 'Barras', icone: Icons.bar_chart_rounded),
                    ItemCapsula(valor: 2, rotulo: 'Rosca', icone: Icons.donut_large_rounded),
                  ],
                  aoMudar: (val) => setState(() => _tipoGrafico = val),
                ),
              ),
            ],
          ),
          const SizedBox(height: Espaco.m),

          // Área do Gráfico Ativo
          Container(
            padding: const EdgeInsets.all(Espaco.m),
            decoration: BoxDecoration(
              color: Cores.superficie,
              borderRadius: BorderRadius.circular(Raio.m),
              border: Border.all(color: Cores.borda),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  flex: 3,
                  child: Center(
                    child: switch (_tipoGrafico) {
                      0 => GraficoRadar(itens: itensRadar, tamanho: 210, cor: corMedia(media)),
                      1 => BarrasHorizontais(itens: itensBarras, linhaMeta: 0.60, corPadrao: corMedia(media), larguraRotulo: 110),
                      _ => Rosca(fatias: fatiasRosca, centro: Formato.porcento(a.frequencia), tamanho: 140),
                    },
                  ),
                ),
                const SizedBox(width: Espaco.m),
                Expanded(
                  flex: 2,
                  child: Container(
                    padding: const EdgeInsets.all(Espaco.m),
                    decoration: BoxDecoration(
                      color: Cores.fundo,
                      borderRadius: BorderRadius.circular(Raio.p),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Média Global', style: TextStyle(fontSize: 11, color: Cores.textoFraco)),
                        Text(Formato.decimal(media), style: TextStyle(fontWeight: FontWeight.w700, fontSize: 18, color: corMedia(media))),
                        const SizedBox(height: 2),
                        const Text('Meta mínima: 6,0', style: TextStyle(fontSize: 10, color: Cores.textoFraco)),
                        const Divider(height: Espaco.m),
                        const Text('Situação:', style: TextStyle(fontSize: 10, color: Cores.textoFraco)),
                        Text(
                          media >= 6.0 && a.frequencia >= 0.75 ? 'Aprovado' : 'Atenção pedagógica',
                          style: TextStyle(fontWeight: FontWeight.w700, fontSize: 12, color: media >= 6.0 ? Cores.sucesso : Cores.perigo),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: Espaco.m),

          // Diagnóstico: O que melhorar & Pontos de atenção
          Container(
            padding: const EdgeInsets.all(Espaco.m),
            decoration: BoxDecoration(
              color: Cores.alerta.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(Raio.m),
              border: Border.all(color: Cores.alerta.withValues(alpha: 0.3)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.trending_up_rounded, color: Cores.alerta, size: 18),
                    const SizedBox(width: Espaco.p),
                    Text('O que a criança tem a melhorar', style: t.titleSmall?.copyWith(fontWeight: FontWeight.w700, color: Cores.alerta)),
                  ],
                ),
                const SizedBox(height: Espaco.p),
                const Text(
                  '• Foco no raciocínio lógico e operações matemáticas básicas.\n'
                  '• Prática diária de leitura e interpretação de textos curtos.\n'
                  '• Pontualidade no retorno do intervalo escolar.',
                  style: TextStyle(fontSize: 12, height: 1.4),
                ),
              ],
            ),
          ),
          const SizedBox(height: Espaco.m),
          Container(
            padding: const EdgeInsets.all(Espaco.m),
            decoration: BoxDecoration(
              color: Cores.info.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(Raio.m),
              border: Border.all(color: Cores.info.withValues(alpha: 0.3)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.lightbulb_outline_rounded, color: Cores.info, size: 18),
                    const SizedBox(width: Espaco.p),
                    Text('Pontos de atenção pedagógica', style: t.titleSmall?.copyWith(fontWeight: FontWeight.w700, color: Cores.info)),
                  ],
                ),
                const SizedBox(height: Espaco.p),
                const Text(
                  '• Excelente convivência em grupo e participação ativa nas aulas.\n'
                  '• Manter o apoio familiar nas lições de casa do contraturno.\n'
                  '• Acompanhar a frequência às sextas-feiras para garantir o mínimo legal.',
                  style: TextStyle(fontSize: 12, height: 1.4),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
