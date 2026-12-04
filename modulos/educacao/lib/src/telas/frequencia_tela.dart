import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nucleo_ui/nucleo_ui.dart';

import '../dados/escopo.dart';
import '../dominio/frequencia.dart';
import '../widgets/comum.dart';
import '../widgets/lancar_chamada_modal.dart';

/// Tela de acompanhamento e lançamento da frequência diária da rede municipal.
class FrequenciaTela extends ConsumerStatefulWidget {
  const FrequenciaTela({super.key});

  static const passos = [
    PassoAjuda(
      titulo: 'Frequência escolar',
      texto: 'Controle diário da presença dos alunos na rede. Gestores e secretários acompanham '
          'em tempo real as chamadas enviadas pelos professores e as pendências de lançamento.',
    ),
    PassoAjuda(
      alvo: 'indicadores',
      titulo: 'Indicadores do dia',
      texto: 'Veja o percentual consolidado de presença na data selecionada, total de ausências '
          'e quantas turmas ainda não registraram a chamada do dia.',
    ),
    PassoAjuda(
      alvo: 'filtros',
      titulo: 'Filtros e busca rápida',
      texto: 'Pesquise por turma, professor ou escola. Filtre as chamadas pendentes ou turmas '
          'com índice crítico de frequência.',
    ),
    PassoAjuda(
      alvo: 'lista',
      titulo: 'Lançamento e conferência',
      texto: 'Abra a chamada da turma para lançamento rápido em lote (todos presentes) ou '
          'conferência individual com justificativa de faltas.',
    ),
  ];

  @override
  ConsumerState<FrequenciaTela> createState() => _FrequenciaTelaState();
}

class _FrequenciaTelaState extends ConsumerState<FrequenciaTela> {
  String _busca = '';
  int _rapido = 0;
  Map<String, Set<String>> _multi = {};
  DateTime? _dataSelecionada;
  List<ResumoFrequenciaTurma>? _resumosMemoria;
  String _ordenacao = 'Chamadas pendentes primeiro';

  @override
  Widget build(BuildContext context) {
    final rede = ref.watch(escopoProvider).redeVisivel;
    final data = _dataSelecionada ?? rede.hoje;
    final resumos = _resumosMemoria ??= gerarResumoFrequencia(rede, data);

    final escolas = [for (final e in rede.escolas) e.nome]..sort();

    final totalMatriculados = resumos.fold<int>(0, (s, r) => s + r.totalMatriculados);
    final totalPresentes = resumos.fold<int>(0, (s, r) => s + r.totalPresentes);
    final totalAusentes = resumos.fold<int>(0, (s, r) => s + r.totalFaltas);
    final pendentes = resumos.where((r) => r.lancamentoPendente).length;
    final taxaMedia = totalMatriculados == 0 ? 0.0 : totalPresentes / totalMatriculados;

    final rapidos = [
      (rotulo: 'Todas', filtro: (ResumoFrequenciaTurma _) => true),
      (rotulo: 'Pendentes', filtro: (ResumoFrequenciaTurma r) => r.lancamentoPendente),
      (rotulo: 'Abaixo de 75%', filtro: (ResumoFrequenciaTurma r) => !r.lancamentoPendente && r.taxaPresenca < .75),
      (rotulo: 'Concluídas', filtro: (ResumoFrequenciaTurma r) => !r.lancamentoPendente),
    ];

    final busca = _busca.toLowerCase();
    final soEscolas = _multi['Escola'] ?? const <String>{};

    final filtrados = [
      for (final r in resumos)
        if (rapidos[_rapido].filtro(r) &&
            (soEscolas.isEmpty || soEscolas.contains(r.escola.nome)) &&
            (busca.isEmpty ||
                r.turma.nome.toLowerCase().contains(busca) ||
                r.turma.codigo.toLowerCase().contains(busca) ||
                r.turma.professor.toLowerCase().contains(busca) ||
                r.escola.nome.toLowerCase().contains(busca)))
          r,
    ];

    switch (_ordenacao) {
      case 'Menor presença (crítica)':
        filtrados.sort((a, b) => a.taxaPresenca.compareTo(b.taxaPresenca));
      case 'Maior presença':
        filtrados.sort((a, b) => b.taxaPresenca.compareTo(a.taxaPresenca));
      case 'Turma (A-Z)':
        filtrados.sort((a, b) => a.turma.nome.compareTo(b.turma.nome));
      case 'Escola (A-Z)':
        filtrados.sort((a, b) => a.escola.nome.compareTo(b.escola.nome));
      case 'Código da turma':
        filtrados.sort((a, b) => a.turma.codigo.compareTo(b.turma.codigo));
      case 'Chamadas pendentes primeiro':
      default:
        filtrados.sort((a, b) {
          if (a.lancamentoPendente != b.lancamentoPendente) {
            return a.lancamentoPendente ? -1 : 1;
          }
          return a.taxaPresenca.compareTo(b.taxaPresenca);
        });
    }

    return TelaPadrao(
      titulo: 'Frequência escolar',
      subtitulo: 'Acompanhamento diário · ${resumos.length} turmas · ${Formato.data(data)}',
      passos: FrequenciaTela.passos,
      filhos: [
        AlvoAjuda(
          id: 'indicadores',
          child: Grade(
            filhos: [
              CartaoIndicador(
                rotulo: 'Taxa de presença hoje',
                valor: Formato.porcento(taxaMedia),
                detalhe: '$totalPresentes de $totalMatriculados alunos',
                icone: Icons.fact_check_outlined,
                cor: corFrequencia(taxaMedia),
              ),
              CartaoIndicador(
                rotulo: 'Total de faltas no dia',
                valor: '$totalAusentes',
                detalhe: 'ausências registradas',
                icone: Icons.person_off_outlined,
                cor: totalAusentes > 0 ? Cores.alerta : Cores.sucesso,
              ),
              CartaoIndicador(
                rotulo: 'Chamadas pendentes',
                valor: '$pendentes',
                detalhe: 'turmas sem lançamento',
                icone: Icons.pending_actions_rounded,
                cor: pendentes > 0 ? Cores.perigo : Cores.sucesso,
              ),
              CartaoIndicador(
                rotulo: 'Turmas ativas',
                valor: '${resumos.length}',
                detalhe: '${rede.escolas.length} escolas',
                icone: Icons.class_outlined,
                cor: Cores.primaria,
              ),
            ],
          ),
        ),
        AlvoAjuda(
          id: 'filtros',
          child: BarraFiltros(
            dica: 'Buscar turma, professor ou escola',
            aoBuscar: (v) => setState(() => _busca = v),
            hoje: rede.hoje,
            rapidos: [for (final r in rapidos) FiltroRapido(r.rotulo)],
            rapidoAtual: _rapido,
            aoMudarRapido: (i) => setState(() => _rapido = i),
            grupos: [GrupoFiltro('Escola', escolas)],
            selecionados: _multi,
            aoMudarSelecionados: (m) => setState(() => _multi = m),
            opcoesOrdenacao: const [
              'Chamadas pendentes primeiro',
              'Menor presença (crítica)',
              'Maior presença',
              'Turma (A-Z)',
              'Escola (A-Z)',
              'Código da turma',
            ],
            ordenacaoAtual: _ordenacao,
            aoMudarOrdenacao: (o) => setState(() => _ordenacao = o),
            aoExportarExcel: () => _exportarFrequencia(context, filtrados, data, formato: 'Excel'),
            aoExportarPdf: () => _exportarFrequencia(context, filtrados, data, formato: 'PDF'),
          ),
        ),
        AlvoAjuda(
          id: 'lista',
          child: ListaCartoes<ResumoFrequenciaTurma>(
            itens: filtrados,
            vazio: const EstadoVazio(
              titulo: 'Nenhuma turma encontrada',
              texto: 'Ajuste os filtros de busca ou escola.',
              icone: Icons.event_busy_rounded,
            ),
            cartao: (r) => CartaoItem(
              inicio: CircleAvatar(
                radius: 18,
                backgroundColor: r.lancamentoPendente ? Cores.alerta.withValues(alpha: .15) : Cores.primariaSuave,
                child: Icon(
                  r.lancamentoPendente ? Icons.hourglass_empty_rounded : Icons.check_circle_outline_rounded,
                  size: 20,
                  color: r.lancamentoPendente ? Cores.alerta : Cores.primaria,
                ),
              ),
              titulo: '${r.turma.codigo} · ${r.turma.nome} (${r.turma.turno.rotulo})',
              subtitulo: '${r.escola.nome} · Professor(a): ${r.turma.professor} · ${r.totalMatriculados} matriculados',
              alerta: r.lancamentoPendente
                  ? (texto: 'Chamada pendente', cor: Cores.alerta)
                  : (r.taxaPresenca < .75 ? (texto: 'Frequência abaixo de 75%', cor: Cores.perigo) : null),
              explicacaoAlerta: r.lancamentoPendente
                  ? 'A chamada desta turma ainda não foi finalizada hoje.'
                  : 'Frequência registrada de ${Formato.porcento(r.taxaPresenca)} está abaixo do limite legal.',
              etiquetas: [
                if (!r.lancamentoPendente) ...[
                  Etiqueta('${r.totalPresentes} presentes', cor: Cores.sucesso),
                  Etiqueta('${r.totalFaltas} faltas', cor: r.totalFaltas > 0 ? Cores.perigo : Cores.sucesso),
                  Etiqueta(Formato.porcento(r.taxaPresenca), cor: corFrequencia(r.taxaPresenca)),
                ] else
                  const Etiqueta('Aguardando envio', cor: Cores.alerta),
              ],
              direita: FilledButton.tonalIcon(
                onPressed: () {
                  mostrarLancarChamadaModal(
                    context,
                    resumo: r,
                    data: data,
                    onSalvar: (presencas) {
                      final presentes = presencas.where((p) => p.tipo == TipoPresenca.presente).length;
                      final faltas = presencas.where((p) => p.tipo != TipoPresenca.presente).length;
                      setState(() {
                        _resumosMemoria = [
                          for (final item in resumos)
                            if (item.turma.id == r.turma.id)
                              ResumoFrequenciaTurma(
                                escola: item.escola,
                                turma: item.turma,
                                totalMatriculados: item.totalMatriculados,
                                totalPresentes: presentes,
                                totalFaltas: faltas,
                                lancamentoPendente: false,
                                ultimaChamada: ChamadaDiaria(
                                  id: 'ch-${item.turma.id}-${data.day}',
                                  escolaId: item.escola.id,
                                  turmaId: item.turma.id,
                                  data: data,
                                  lancadoPor: item.turma.professor,
                                  presencas: presencas,
                                ),
                              )
                            else
                              item,
                        ];
                      });
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Chamada de ${r.turma.nome} registrada com sucesso.')),
                      );
                    },
                  );
                },
                icon: const Icon(Icons.fact_check_outlined, size: 16),
                label: Text(r.lancamentoPendente ? 'Lançar chamada' : 'Editar chamada'),
              ),
            ),
          ),
        ),
      ],
    );
  }

  void _exportarFrequencia(BuildContext context, List<ResumoFrequenciaTurma> turmas, DateTime data, {required String formato}) {
    mostrarPreviaExportacaoModal(
      context,
      titulo: 'Boletim Diário de Frequência da Rede',
      subtitulo: 'Data: ${Formato.data(data)} · ${turmas.length} turmas · Formato: $formato',
      colunas: const ['Código', 'Turma', 'Escola', 'Professor', 'Matriculados', 'Presentes', 'Faltas', 'Taxa Presença', 'Situação'],
      linhas: [
        for (final r in turmas)
          [
            r.turma.codigo,
            '${r.turma.nome} (${r.turma.turno.rotulo})',
            r.escola.nome,
            r.turma.professor,
            '${r.totalMatriculados}',
            '${r.totalPresentes}',
            '${r.totalFaltas}',
            Formato.porcento(r.taxaPresenca),
            r.lancamentoPendente ? 'Pendente' : 'Lançado',
          ],
      ],
      aoBaixarExcel: () {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Planilha Excel de Frequência gerada com sucesso.')),
        );
      },
      aoBaixarPdf: () {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Boletim de Frequência baixado em PDF.')),
        );
      },
    );
  }
}
