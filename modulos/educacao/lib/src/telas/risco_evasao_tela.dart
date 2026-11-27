import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nucleo_ui/nucleo_ui.dart';

import '../dados/escopo.dart';
import '../dados/providers.dart';
import '../dominio/evasao.dart';
import '../widgets/colunas_grade_extra.dart';
import '../widgets/comum.dart';
import '../widgets/ficha_busca_ativa.dart';

/// Tela de monitoramento de risco de evasão escolar e busca ativa.
class RiscoEvasaoTela extends ConsumerStatefulWidget {
  const RiscoEvasaoTela({super.key});

  static const passos = [
    PassoAjuda(
      titulo: 'Risco de evasão escolar',
      texto: 'Esta tela monitora os sinais precoces de abandono escolar na rede. O sistema '
          'cruza frequência baixa, faltas consecutivas, rendimento em queda e vulnerabilidade social '
          'para antecipar a ação pedagógica antes que o aluno evada.',
    ),
    PassoAjuda(
      alvo: 'indicadores',
      titulo: 'Indicadores de risco',
      texto: 'Acompanhe o total de alunos em risco crítico e alto, crianças do Bolsa Família '
          'em perigo de perder o benefício e os processos de busca ativa já em andamento.',
    ),
    PassoAjuda(
      alvo: 'filtros',
      titulo: 'Filtros e busca inteligente',
      texto: 'Busque pelo nome do aluno ou responsável (Ctrl K). Alterne entre os filtros rápidos '
          'ou use o multifiltro para selecionar escolas ou etapas específicas da busca ativa.',
    ),
    PassoAjuda(
      alvo: 'lista',
      titulo: 'Alunos e ações de busca ativa',
      texto: 'Os alunos com maior risco aparecem no topo. O alerta vermelho pulsa nos casos críticos. '
          'Toque em "Avisar família" para enviar notificação automática ou em "Busca ativa" para '
          'registrar contatos, visitas domiciliares e encaminhamentos ao Conselho Tutelar.',
    ),
  ];

  @override
  ConsumerState<RiscoEvasaoTela> createState() => _RiscoEvasaoTelaState();
}

class _RiscoEvasaoTelaState extends ConsumerState<RiscoEvasaoTela> {
  String _busca = '';
  int _rapido = 0;
  String _ordenacao = 'Maior risco (crítico primeiro)';
  Map<String, Set<String>> _multi = {};

  @override
  Widget build(BuildContext context) {
    final rede = ref.watch(escopoProvider).redeVisivel;
    final listaRisco = ref.watch(riscoEvasaoProvider);
    final t = Theme.of(context).textTheme;

    final escolas = [for (final e in rede.escolas) e.nome]..sort();
    final etapas = [for (final s in StatusBuscaAtiva.values) s.rotulo];

    final contaCritico = listaRisco.where((r) => r.nivel == NivelRisco.critico).length;
    final contaAlto = listaRisco.where((r) => r.nivel == NivelRisco.alto).length;
    final contaBolsa = listaRisco.where((r) => r.aluno.bolsaFamilia && r.nivel != NivelRisco.baixo).length;
    final contaEmAndamento = listaRisco.where((r) =>
        r.statusBuscaAtiva != StatusBuscaAtiva.pendente &&
        r.statusBuscaAtiva != StatusBuscaAtiva.resolvido).length;

    final rapidos = [
      (rotulo: 'Todos', filtro: (RiscoAluno _) => true),
      (rotulo: 'Risco crítico', filtro: (RiscoAluno r) => r.nivel == NivelRisco.critico),
      (rotulo: 'Risco alto', filtro: (RiscoAluno r) => r.nivel == NivelRisco.alto),
      (rotulo: 'Bolsa Família', filtro: (RiscoAluno r) => r.aluno.bolsaFamilia && r.nivel != NivelRisco.baixo),
    ];

    final busca = _busca.toLowerCase();
    final soEscolas = _multi['Escola'] ?? const <String>{};
    final soEtapas = _multi['Etapa busca ativa'] ?? const <String>{};

    final filtrados = [
      for (final r in listaRisco)
        if (rapidos[_rapido].filtro(r) &&
            (soEscolas.isEmpty || soEscolas.contains(r.escola.nome)) &&
            (soEtapas.isEmpty || soEtapas.contains(r.statusBuscaAtiva.rotulo)) &&
            (busca.isEmpty ||
                r.aluno.nome.toLowerCase().contains(busca) ||
                r.aluno.codigo.toLowerCase().contains(busca) ||
                r.aluno.responsavel.toLowerCase().contains(busca) ||
                r.escola.nome.toLowerCase().contains(busca)))
          r,
    ];

    switch (_ordenacao) {
      case 'Menor risco':
        filtrados.sort((a, b) => a.pontuacao.compareTo(b.pontuacao));
      case 'Nome (A-Z)':
        filtrados.sort((a, b) => a.aluno.nome.compareTo(b.aluno.nome));
      case 'Código (RA)':
        filtrados.sort((a, b) => a.aluno.codigo.compareTo(b.aluno.codigo));
      case 'Frequência (menor primeiro)':
        filtrados.sort((a, b) => a.aluno.frequencia.compareTo(b.aluno.frequencia));
      case 'Maior risco (crítico primeiro)':
      default:
        filtrados.sort((a, b) => b.pontuacao.compareTo(a.pontuacao));
    }

    return TelaPadrao(
      titulo: 'Risco de evasão',
      subtitulo: 'Monitoramento da frequência e busca ativa · ${listaRisco.length} alunos acompanhados',
      passos: RiscoEvasaoTela.passos,
      filhos: [
        AlvoAjuda(
          id: 'indicadores',
          child: Grade(
            filhos: [
              CartaoIndicador(
                rotulo: 'Risco crítico',
                valor: '$contaCritico',
                detalhe: 'busca ativa urgente',
                icone: Icons.warning_rounded,
                cor: Cores.perigo,
              ),
              CartaoIndicador(
                rotulo: 'Risco alto',
                valor: '$contaAlto',
                detalhe: 'acompanhamento escolar',
                icone: Icons.priority_high_rounded,
                cor: Cores.alerta,
              ),
              CartaoIndicador(
                rotulo: 'Bolsa Família em risco',
                valor: '$contaBolsa',
                detalhe: 'condicionalidade ameaçada',
                icone: Icons.account_balance_wallet_outlined,
                cor: Cores.perigo,
              ),
              CartaoIndicador(
                rotulo: 'Buscas ativas ativas',
                valor: '$contaEmAndamento',
                detalhe: 'contatos e visitas em curso',
                icone: Icons.support_agent_rounded,
                cor: Cores.info,
              ),
            ],
          ),
        ),
        AlvoAjuda(
          id: 'filtros',
          child: BarraFiltros(
            dica: 'Buscar por código (RA), aluno, responsável ou escola',
            aoBuscar: (v) => setState(() => _busca = v),
            hoje: rede.hoje,
            rapidos: [for (final r in rapidos) FiltroRapido(r.rotulo)],
            rapidoAtual: _rapido,
            aoMudarRapido: (i) => setState(() => _rapido = i),
            grupos: [
              GrupoFiltro('Escola', escolas),
              GrupoFiltro('Etapa busca ativa', etapas),
            ],
            selecionados: _multi,
            aoMudarSelecionados: (m) => setState(() => _multi = m),
            opcoesOrdenacao: const [
              'Maior risco (crítico primeiro)',
              'Menor risco',
              'Nome (A-Z)',
              'Código (RA)',
              'Frequência (menor primeiro)',
            ],
            ordenacaoAtual: _ordenacao,
            aoMudarOrdenacao: (o) => setState(() => _ordenacao = o),
            aoExportarExcel: () => _exportarRisco(context, filtrados, formato: 'Excel (CSV)'),
            aoExportarPdf: () => _exportarRisco(context, filtrados, formato: 'PDF'),
          ),
        ),
        AlvoAjuda(
          id: 'lista',
          child: VisaoDados<RiscoAluno>(
            titulo: 'Risco de Evasão Escolar e Busca Ativa',
            itens: filtrados,
            colunas: colunasRiscoEvasao(),
            chaveItem: (r) => r.aluno.id,
            aoTocarItem: (r) => mostrarFichaBuscaAtiva(
              context,
              risco: r,
              onSalvar: (status, detalhe, resp) {
                ref.read(riscoEvasaoProvider.notifier).registrarAcaoBuscaAtiva(
                  alunoId: r.aluno.id,
                  novoStatus: status,
                  detalhe: detalhe,
                  responsavel: resp,
                );
              },
            ),
            construtorCartoes: (context, itens) => ListaCartoes<RiscoAluno>(
              itens: itens,
              vazio: const EstadoVazio(
                titulo: 'Nenhum aluno encontrado',
                texto: 'Ajuste os filtros rápidos, o multifiltro ou o termo da pesquisa.',
                icone: Icons.search_off_rounded,
              ),
              cartao: (r) => CartaoItem(
                inicio: Iniciais(r.aluno.nome, cor: r.nivel.cor),
                titulo: '${r.aluno.codigo} · ${r.aluno.nome}',
                subtitulo: '${r.turma.nome} · ${r.escola.nome} · Resp.: ${r.aluno.responsavel}',
                alerta: switch (r.nivel) {
                  NivelRisco.critico => (texto: 'Risco crítico (${r.pontuacao}/100)', cor: Cores.perigo),
                  NivelRisco.alto => (texto: 'Risco alto (${r.pontuacao}/100)', cor: Cores.alerta),
                  _ => null,
                },
                explicacaoAlerta: 'Pontuação de risco: ${r.pontuacao}/100. Motivos: ${r.motivos.join(' · ')}',
                etiquetas: [
                  Etiqueta(
                    'Frequência: ${Formato.porcento(r.aluno.frequencia)}',
                    cor: corFrequencia(r.aluno.frequencia),
                  ),
                  if (r.aluno.bolsaFamilia)
                    const Etiqueta('Bolsa Família', cor: Cores.alerta, icone: Icons.verified_user_outlined),
                  if (r.aluno.transporte)
                    const Etiqueta('Transporte rural', cor: Cores.info, icone: Icons.directions_bus_outlined),
                  Etiqueta(r.statusBuscaAtiva.rotulo, cor: r.statusBuscaAtiva.cor),
                ],
                detalhe: Text(
                  'Fatores identificados: ${r.motivos.join(' · ')}',
                  style: t.bodySmall?.copyWith(color: Cores.textoFraco),
                ),
                direita: Wrap(
                  spacing: Espaco.p,
                  runSpacing: Espaco.xs,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    if (r.notificadoEm == null)
                      OutlinedButton.icon(
                        onPressed: () {
                          ref.read(riscoEvasaoProvider.notifier).notificarFamilia(r.aluno.id);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text('Aviso automático enviado ao responsável de ${r.aluno.nome}.')),
                          );
                        },
                        icon: const Icon(Icons.notifications_active_outlined, size: 16),
                        label: const Text('Avisar família'),
                      )
                    else
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: Espaco.p),
                        child: Text(
                          'Avisado em ${Formato.data(r.notificadoEm!)}',
                          style: t.bodySmall?.copyWith(color: Cores.sucesso, fontWeight: FontWeight.w600),
                        ),
                      ),
                    FilledButton.tonal(
                      onPressed: () {
                        mostrarFichaBuscaAtiva(
                          context,
                          risco: r,
                          onSalvar: (status, detalhe, resp) {
                            ref.read(riscoEvasaoProvider.notifier).registrarAcaoBuscaAtiva(
                              alunoId: r.aluno.id,
                              novoStatus: status,
                              detalhe: detalhe,
                              responsavel: resp,
                            );
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text('Ação de busca ativa registrada para ${r.aluno.nome}.')),
                            );
                          },
                        );
                      },
                      child: const Text('Busca ativa'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  void _exportarRisco(
    BuildContext context,
    List<RiscoAluno> lista, {
    required String formato,
  }) {
    final criticos = lista.where((r) => r.nivel == NivelRisco.critico).length;
    final bolsa = lista.where((r) => r.aluno.bolsaFamilia && r.nivel != NivelRisco.baixo).length;
    mostrarPreviaExportacaoModal(
      context,
      titulo: 'Monitoramento de Risco de Evasão e Busca Ativa',
      subtitulo: 'Lista nominal de alunos acompanhados (${lista.length} registros) · Formato: $formato',
      colunas: const [
        'Código (RA)',
        'Aluno',
        'Turma',
        'Escola',
        'Pontuação',
        'Nível de Risco',
        'Frequência',
        'Faltas Consec.',
        'Bolsa Família',
        'Busca Ativa',
      ],
      linhas: [
        for (final r in lista)
          [
            r.aluno.codigo,
            r.aluno.nome,
            r.turma.nome,
            r.escola.nome,
            '${r.pontuacao}/100',
            r.nivel.rotulo,
            Formato.porcento(r.aluno.frequencia),
            '${r.faltasConsecutivas}',
            r.aluno.bolsaFamilia ? 'Sim' : 'Não',
            r.statusBuscaAtiva.rotulo,
          ],
      ],
      leituraResumo: 'Casos em risco crítico: $criticos. Alunos com Bolsa Família em risco de cancelamento: $bolsa.',
      aoBaixarExcel: () {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Planilha Excel de Evasão Escolar gerada com sucesso.')),
        );
      },
      aoBaixarPdf: () {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Relatório PDF de Evasão Escolar baixado com sucesso.')),
        );
      },
    );
  }
}
