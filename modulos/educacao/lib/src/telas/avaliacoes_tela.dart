import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nucleo_ui/nucleo_ui.dart';

import '../dados/pedagogico_demo.dart';
import '../dominio/pedagogico.dart';

/// 033 · Avaliações e simulados: apuração por leitura de gabarito (foto) e desempenho por habilidade BNCC.
class AvaliacoesTela extends ConsumerStatefulWidget {
  const AvaliacoesTela({super.key});

  static const passos = [
    PassoAjuda(
      titulo: 'Avaliações e simulados',
      texto: 'Corrija cartões-resposta pela foto do gabarito e acompanhe o percentual de acerto por habilidade da BNCC.',
    ),
    PassoAjuda(alvo: 'corrigir', titulo: 'Corrigir por foto (OMR)', texto: 'Simule a leitura em lote dos gabaritos pela câmera, atualizando o painel instantaneamente.'),
    PassoAjuda(alvo: 'habilidades', titulo: 'Desempenho por habilidade', texto: 'Toque num simulado à esquerda para analisar cada descritor BNCC/SAEB ao lado.'),
  ];

  @override
  ConsumerState<AvaliacoesTela> createState() => _AvaliacoesTelaState();
}

class _AvaliacoesTelaState extends ConsumerState<AvaliacoesTela> {
  String _busca = '';
  String? _selecionadoId;

  @override
  Widget build(BuildContext context) {
    final simulados = ref.watch(simuladosProvider);
    final q = _busca.trim().toLowerCase();
    final filtrados = [
      for (final s in simulados)
        if (q.isEmpty || s.titulo.toLowerCase().contains(q) || s.etapa.toLowerCase().contains(q)) s,
    ];
    final ativo = filtrados.isEmpty
        ? simulados.first
        : filtrados.firstWhere((s) => s.id == _selecionadoId, orElse: () => filtrados.first);

    final totalFotos = simulados.fold(0, (a, s) => a + s.gabaritosCorrigidosFoto);

    return TelaPadrao(
      titulo: 'Avaliações e simulados',
      subtitulo: 'Apuração por leitura de gabarito (foto/OMR) e análise por descritor BNCC',
      passos: AvaliacoesTela.passos,
      acoes: [
        AlvoAjuda(
          id: 'corrigir',
          child: FilledButton.icon(
            onPressed: () => _simularLeituraGabarito(context, ativo),
            icon: const Icon(Icons.camera_alt_outlined, size: 18),
            label: const Text('Corrigir gabarito (foto)'),
          ),
        ),
      ],
      filhos: [
        Grade(
          filhos: [
            CartaoIndicador(rotulo: 'Simulados aplicados', valor: '${simulados.length}', detalhe: 'diagnósticas na rede', icone: Icons.quiz_outlined, cor: Cores.primaria),
            CartaoIndicador(rotulo: 'Gabaritos lidos (foto)', valor: Formato.inteiro(totalFotos), variacao: '↑ instantâneo', detalhe: 'correção automática', icone: Icons.document_scanner_outlined, cor: Cores.sucesso),
            CartaoIndicador(rotulo: 'Média global', valor: Formato.decimal(ativo.mediaGeral), detalhe: 'em ${ativo.codigo}', icone: Icons.auto_graph_rounded, cor: Cores.info),
          ],
        ),
        BlocoLeituraIA(
          resumo: 'No simulado "${ativo.titulo}", a habilidade EF09MA13 (proporcionalidade) apresentou menor índice de acerto (59%). '
              'Recomenda-se oficina de recomposição no HTPC da próxima semana.',
          nivel: NivelLeituraIA.medio,
        ),
        BarraFiltros(
          dica: 'Buscar simulado, código ou etapa escolar',
          aoBuscar: (v) => setState(() => _busca = v),
          aoExportarExcel: () => _exportar(context, filtrados),
          aoExportarPdf: () => _exportar(context, filtrados),
        ),
        AlvoAjuda(
          id: 'habilidades',
          child: SplitDetalhe(
            flexLista: 5,
            flexDetalhe: 5,
            lista: ListaCartoes<SimuladoRede>(
              itens: filtrados,
              cartao: (s) => CartaoItem(
                inicio: Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(color: Cores.primariaSuave, borderRadius: BorderRadius.circular(Raio.m)),
                  child: const Icon(Icons.analytics_outlined, color: Cores.primaria),
                ),
                titulo: s.titulo,
                subtitulo: '${s.codigo} · ${s.etapa} · ${Formato.diaMes(s.data)}',
                etiquetas: [
                  Etiqueta('${s.gabaritosCorrigidosFoto}/${s.participantes} gabaritos lidos', cor: Cores.sucesso),
                  Etiqueta('Média ${Formato.decimal(s.mediaGeral)}', cor: Cores.info),
                ],
                onTap: () => setState(() => _selecionadoId = s.id),
              ),
            ),
            detalhe: Superficie(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text('Desempenho por habilidade · ${ativo.codigo}', style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: Espaco.m),
                  BarrasHorizontais(
                    larguraRotulo: 190,
                    linhaMeta: 0.7,
                    itens: [
                      for (final h in ativo.habilidades)
                        ItemGrafico(
                          '${h.codigo} · ${h.descricao}',
                          h.acerto,
                          cor: h.acerto >= 0.75 ? Cores.sucesso : (h.acerto >= 0.65 ? Cores.alerta : Cores.perigo),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  void _simularLeituraGabarito(BuildContext context, SimuladoRede s) {
    mostrarModal<void>(
      context,
      titulo: 'Leitura óptica de gabarito por foto',
      subtitulo: '${s.codigo} · ${s.titulo}',
      conteudo: (_) => const Column(
        children: [
          Emblema3D(assetNome: 'sucesso.png', iconeFallback: Icons.camera_enhance_rounded, tamanho: 68),
          SizedBox(height: Espaco.m),
          DicaSistema(texto: 'Pronto para escanear lote de 15 cartões-resposta da turma pela câmera e atualizar os descritores BNCC.'),
        ],
      ),
      acoes: (ctx) => [
        TextButton(onPressed: () => Navigator.of(ctx).pop(), child: const Text('Cancelar')),
        FilledButton.icon(
          onPressed: () {
            ref.read(simuladosProvider.notifier).registrarCorrecaoFoto(s.id, 15);
            Navigator.of(ctx).pop();
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('15 gabaritos corrigidos por foto e computados na apuração!')),
            );
          },
          icon: const Icon(Icons.check_rounded, size: 18),
          label: const Text('Processar 15 gabaritos'),
        ),
      ],
    );
  }

  void _exportar(BuildContext context, List<SimuladoRede> lista) {
    mostrarPreviaExportacaoModal(
      context,
      titulo: 'Resultado Consolidado de Avaliações e Simulados',
      subtitulo: '${lista.length} avaliações',
      colunas: const ['Código', 'Avaliação', 'Etapa', 'Gabaritos Lidos', 'Média'],
      linhas: [
        for (final s in lista) [s.codigo, s.titulo, s.etapa, '${s.gabaritosCorrigidosFoto}', Formato.decimal(s.mediaGeral)],
      ],
    );
  }
}
