import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nucleo_ui/nucleo_ui.dart';

import '../dados/providers.dart';
import '../dominio/calendario.dart';

/// Tela de gestão do calendário letivo anual com contagem automática dos 200 dias letivos.
class CalendarioTela extends ConsumerStatefulWidget {
  const CalendarioTela({super.key});

  static const passos = [
    PassoAjuda(
      titulo: 'Calendário escolar oficial',
      texto: 'Planejamento de todo o ano letivo da rede municipal: feriados, recessos, '
          'dias letivos, reuniões pedagógicas (HTPC) e conselhos de classe.',
    ),
    PassoAjuda(
      alvo: 'indicadores',
      titulo: 'Contagem dos 200 dias letivos',
      texto: 'O sistema calcula automaticamente o total de dias letivos cadastrados para '
          'garantir conformidade com o mínimo obrigatório de 200 dias da LDB 9.394/96.',
    ),
    PassoAjuda(
      alvo: 'filtros',
      titulo: 'Filtros por período e tipo',
      texto: 'Filtre por tipo de evento (dias letivos, feriados, planejamento) ou selecione '
          'um bimestre específico no multifiltro.',
    ),
    PassoAjuda(
      alvo: 'lista',
      titulo: 'Eventos cadastrados',
      texto: 'Veja as datas importantes organizadas em ordem cronológica. Toque em "Novo evento" '
          'para adicionar um dia letivo ou suspensão de aulas.',
    ),
  ];

  @override
  ConsumerState<CalendarioTela> createState() => _CalendarioTelaState();
}

class _CalendarioTelaState extends ConsumerState<CalendarioTela> {
  String _busca = '';
  int _rapido = 0;
  String _ordenacao = 'Data (cronológica)';
  Map<String, Set<String>> _multi = {};
  CalendarioEscolar? _calendarioMemoria;

  @override
  Widget build(BuildContext context) {
    final rede = ref.watch(redeProvider);
    final cal = _calendarioMemoria ??= gerarCalendarioPadrao(rede.hoje.year);

    final rapidos = [
      (rotulo: 'Todos os eventos', filtro: (EventoCalendario _) => true),
      (rotulo: 'Dias letivos', filtro: (EventoCalendario e) => e.tipo == TipoEventoCalendario.diaLetivo),
      (rotulo: 'Feriados e recessos', filtro: (EventoCalendario e) => e.tipo == TipoEventoCalendario.feriado || e.tipo == TipoEventoCalendario.recesso),
      (rotulo: 'Planejamento / HTPC', filtro: (EventoCalendario e) => e.tipo == TipoEventoCalendario.planejamento || e.tipo == TipoEventoCalendario.conselhoClasse),
    ];

    final busca = _busca.toLowerCase();
    final soBimestres = _multi['Bimestre'] ?? const <String>{};

    final filtrados = [
      for (final e in cal.eventos)
        if (rapidos[_rapido].filtro(e) &&
            (soBimestres.isEmpty || (e.bimestre != null && soBimestres.contains('${e.bimestre}º Bimestre'))) &&
            (busca.isEmpty ||
                e.titulo.toLowerCase().contains(busca) ||
                e.codigo.toLowerCase().contains(busca) ||
                e.tipo.rotulo.toLowerCase().contains(busca)))
          e,
    ];

    switch (_ordenacao) {
      case 'Data (inversa)':
        filtrados.sort((a, b) => b.data.compareTo(a.data));
      case 'Título (A-Z)':
        filtrados.sort((a, b) => a.titulo.compareTo(b.titulo));
      case 'Classificação':
        filtrados.sort((a, b) => a.tipo.rotulo.compareTo(b.tipo.rotulo));
      case 'Código':
        filtrados.sort((a, b) => a.codigo.compareTo(b.codigo));
      case 'Data (cronológica)':
      default:
        filtrados.sort((a, b) => a.data.compareTo(b.data));
    }

    return TelaPadrao(
      titulo: 'Calendário letivo',
      subtitulo: 'Ano letivo ${cal.ano} · ${cal.totalDiasLetivos} dias letivos garantidos',
      passos: CalendarioTela.passos,
      acoes: [
        FilledButton.icon(
          onPressed: () => _mostrarNovoEventoModal(context),
          icon: const Icon(Icons.add_rounded, size: 18),
          label: const Text('Novo evento'),
        ),
      ],
      filhos: [
        AlvoAjuda(
          id: 'indicadores',
          child: Column(
            children: [
              Grade(
                filhos: [
                  CartaoIndicador(
                    rotulo: 'Dias letivos previstos',
                    valor: '${cal.totalDiasLetivos}',
                    detalhe: 'mínimo legal: 200 dias (LDB)',
                    icone: Icons.calendar_month_outlined,
                    cor: cal.cumpreMetaLegal ? Cores.sucesso : Cores.perigo,
                  ),
                  CartaoIndicador(
                    rotulo: 'Feriados e recessos',
                    valor: '${cal.eventos.where((e) => e.tipo == TipoEventoCalendario.feriado || e.tipo == TipoEventoCalendario.recesso).length}',
                    detalhe: 'dias sem aula',
                    icone: Icons.beach_access_outlined,
                    cor: Cores.alerta,
                  ),
                  CartaoIndicador(
                    rotulo: 'Reuniões e HTPC',
                    valor: '${cal.eventos.where((e) => e.tipo == TipoEventoCalendario.planejamento).length}',
                    detalhe: 'formação pedagógica',
                    icone: Icons.groups_outlined,
                    cor: Cores.inclusao,
                  ),
                  CartaoIndicador(
                    rotulo: 'Conselhos de classe',
                    valor: '${cal.eventos.where((e) => e.tipo == TipoEventoCalendario.conselhoClasse).length}',
                    detalhe: 'avaliação bimestral',
                    icone: Icons.fact_check_outlined,
                    cor: Cores.info,
                  ),
                ],
              ),
              const SizedBox(height: Espaco.m),
              if (!cal.cumpreMetaLegal)
                Aviso(
                  titulo: 'Alerta: Meta de 200 dias letivos não atingida',
                  texto: 'O calendário atual possui apenas ${cal.totalDiasLetivos} dias letivos. '
                      'Faltam ${cal.diasFaltantes} dias para cumprir a obrigatoriedade da LDB.',
                  cor: Cores.perigo,
                  icone: Icons.warning_amber_rounded,
                )
              else
                Aviso(
                  titulo: 'Calendário em plena conformidade com a LDB 9.394/96',
                  texto: 'Total de ${cal.totalDiasLetivos} dias letivos atende a meta mínima com margem de segurança.',
                  cor: Cores.sucesso,
                  icone: Icons.verified_outlined,
                ),
            ],
          ),
        ),
        AlvoAjuda(
          id: 'filtros',
          child: BarraFiltros(
            dica: 'Buscar por código, feriado, dia letivo ou planejamento',
            aoBuscar: (v) => setState(() => _busca = v),
            hoje: rede.hoje,
            rapidos: [for (final r in rapidos) FiltroRapido(r.rotulo)],
            rapidoAtual: _rapido,
            aoMudarRapido: (i) => setState(() => _rapido = i),
            grupos: const [
              GrupoFiltro('Bimestre', ['1º Bimestre', '2º Bimestre', '3º Bimestre', '4º Bimestre']),
            ],
            selecionados: _multi,
            aoMudarSelecionados: (m) => setState(() => _multi = m),
            opcoesOrdenacao: const [
              'Data (cronológica)',
              'Data (inversa)',
              'Título (A-Z)',
              'Classificação',
              'Código',
            ],
            ordenacaoAtual: _ordenacao,
            aoMudarOrdenacao: (o) => setState(() => _ordenacao = o),
            aoExportarExcel: () => _exportarCalendario(context, filtrados, cal, formato: 'Excel (CSV)'),
            aoExportarPdf: () => _exportarCalendario(context, filtrados, cal, formato: 'PDF'),
          ),
        ),
        AlvoAjuda(
          id: 'lista',
          child: ListaCartoes<EventoCalendario>(
            itens: filtrados,
            vazio: const EstadoVazio(
              titulo: 'Nenhum evento no calendário',
              texto: 'Ajuste os filtros de pesquisa.',
              icone: Icons.calendar_today_outlined,
            ),
            cartao: (e) => CartaoItem(
              inicio: CircleAvatar(
                radius: 18,
                backgroundColor: e.tipo.cor.withValues(alpha: .15),
                child: Icon(
                  e.tipo == TipoEventoCalendario.diaLetivo
                      ? Icons.check_circle_outline_rounded
                      : (e.tipo == TipoEventoCalendario.feriado ? Icons.event_busy_rounded : Icons.event_note_rounded),
                  size: 20,
                  color: e.tipo.cor,
                ),
              ),
              titulo: '${e.codigo} · ${e.titulo}',
              subtitulo: '${Formato.data(e.data)}${e.bimestre != null ? ' · ${e.bimestre}º Bimestre' : ''}',
              etiquetas: [
                Etiqueta(e.tipo.rotulo, cor: e.tipo.cor),
                if (e.bimestre != null) Etiqueta('${e.bimestre}º Bimestre', cor: Cores.primaria),
              ],
              detalhe: Text(
                e.tipo.descricao,
                style: const TextStyle(fontSize: 12, color: Cores.textoFraco),
              ),
            ),
          ),
        ),
      ],
    );
  }

  void _exportarCalendario(
    BuildContext context,
    List<EventoCalendario> lista,
    CalendarioEscolar cal, {
    required String formato,
  }) {
    mostrarPreviaExportacaoModal(
      context,
      titulo: 'Calendário Letivo Oficial',
      subtitulo: 'Ano Letivo ${cal.ano} (${lista.length} eventos) · Formato: $formato',
      colunas: const [
        'Código',
        'Data',
        'Título / Atividade',
        'Classificação',
        'Bimestre',
        'Conta p/ LDB',
      ],
      linhas: [
        for (final e in lista)
          [
            e.codigo,
            Formato.data(e.data),
            e.titulo,
            e.tipo.rotulo,
            e.bimestre != null ? '${e.bimestre}º Bimestre' : '—',
            e.tipo == TipoEventoCalendario.diaLetivo ? 'Sim' : 'Não',
          ],
      ],
      leituraResumo: 'Total de ${cal.totalDiasLetivos} dias letivos computados. Status LDB: ${cal.cumpreMetaLegal ? 'Conforme (>= 200 dias)' : 'Abaixo do mínimo legal'}.',
      aoBaixarExcel: () {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Planilha Excel do Calendário Letivo gerada com sucesso.')),
        );
      },
      aoBaixarPdf: () {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Documento PDF do Calendário Letivo baixado com sucesso.')),
        );
      },
    );
  }

  void _mostrarNovoEventoModal(BuildContext context) {
    final tituloCtrl = TextEditingController();
    var tipo = TipoEventoCalendario.diaLetivo;
    final data = DateTime.now();

    mostrarModal(
      context,
      titulo: 'Novo evento no calendário',
      subtitulo: 'Inclusão de dia letivo ou atividade escolar',
      conteudo: (ctx) => StatefulBuilder(
        builder: (ctx, setMState) => SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextField(
                controller: tituloCtrl,
                decoration: const InputDecoration(labelText: 'Título do evento ou atividade', border: OutlineInputBorder()),
              ),
              const SizedBox(height: Espaco.m),
              DropdownButtonFormField<TipoEventoCalendario>(
                initialValue: tipo,
                decoration: const InputDecoration(labelText: 'Classificação do dia', border: OutlineInputBorder()),
                items: [
                  for (final tp in TipoEventoCalendario.values)
                    DropdownMenuItem(value: tp, child: Text(tp.rotulo)),
                ],
                onChanged: (v) {
                  if (v != null) setMState(() => tipo = v);
                },
              ),
              const SizedBox(height: Espaco.g),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(onPressed: () => Navigator.of(ctx).pop(), child: const Text('Cancelar')),
                  const SizedBox(width: Espaco.m),
                  FilledButton.icon(
                    onPressed: () {
                      final t = tituloCtrl.text.trim();
                      if (t.isNotEmpty) {
                        setState(() {
                          final novo = EventoCalendario(
                            id: 'c-novo-${DateTime.now().millisecondsSinceEpoch}',
                            data: data,
                            titulo: t,
                            tipo: tipo,
                          );
                          final calAtual = _calendarioMemoria!;
                          final novosDias = tipo == TipoEventoCalendario.diaLetivo
                              ? calAtual.totalDiasLetivos + 1
                              : calAtual.totalDiasLetivos;
                          _calendarioMemoria = CalendarioEscolar(
                            ano: calAtual.ano,
                            eventos: [...calAtual.eventos, novo],
                            totalDiasLetivos: novosDias,
                          );
                        });
                        Navigator.of(ctx).pop();
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Evento adicionado ao calendário escolar.')),
                        );
                      }
                    },
                    icon: const Icon(Icons.check_rounded, size: 18),
                    label: const Text('Salvar evento'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
