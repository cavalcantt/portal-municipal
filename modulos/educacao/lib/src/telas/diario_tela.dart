import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:nucleo_ui/nucleo_ui.dart';

import '../dados/escopo.dart';
import '../dados/plano_aula_demo.dart';
import '../dominio/diario.dart';
import '../dominio/modelos.dart';
import '../dominio/plano_aula.dart';
import '../dominio/rede.dart';
import '../widgets/comum.dart';

/// Tela de Diário de Classe Online com conteúdo pedagógico, notas em tabela e supervisão.
class DiarioTela extends ConsumerStatefulWidget {
  const DiarioTela({super.key});

  static const passos = [
    PassoAjuda(
      titulo: 'Diário de classe online',
      texto: 'Registro de conteúdos ministrados, tarefas de casa e notas bimestrais. '
          'A coordenação e a supervisão escolar acompanham as pendências em tempo real.',
    ),
    PassoAjuda(
      alvo: 'indicadores',
      titulo: 'Indicadores e supervisão',
      texto: 'Monitore aulas registradas na semana, pendências de validação da supervisão '
          'e percentual de turmas com o diário em dia.',
    ),
    PassoAjuda(
      alvo: 'filtros',
      titulo: 'Filtros rápidos',
      texto: 'Filtre aulas com pendência da supervisão, selecione disciplinas ou busque por '
          'conteúdo pedagógico ministrado.',
    ),
    PassoAjuda(
      alvo: 'conteudo',
      titulo: 'Conteúdos e digitação de notas',
      texto: 'Alterne entre o registro de conteúdos lecionados e a tabela de notas com '
          'digitação em sequência para fechamento do bimestre.',
    ),
  ];

  @override
  ConsumerState<DiarioTela> createState() => _DiarioTelaState();
}

class _DiarioTelaState extends ConsumerState<DiarioTela> {
  String _busca = '';
  int _rapido = 0;
  bool _modoNotas = false;
  Map<String, Set<String>> _multi = {};
  List<DiarioAula>? _diariosMemoria;
  String? _turmaNotasId;
  String _ordenacao = 'Data mais recente';

  @override
  Widget build(BuildContext context) {
    final rede = ref.watch(escopoProvider).redeVisivel;
    final planosAprovados = ref.watch(planosAulaProvider).where((p) => p.status == StatusPlanoAula.aprovado).length;
    final diarios = _diariosMemoria ??= gerarDiariosRede(rede);
    final t = Theme.of(context).textTheme;

    final escolas = [for (final e in rede.escolas) e.nome]..sort();
    final pendentes = diarios.where((d) => d.pendenteSupervisao).length;

    final rapidos = [
      (rotulo: 'Todos', filtro: (DiarioAula _) => true),
      (rotulo: 'Pendência supervisão', filtro: (DiarioAula d) => d.pendenteSupervisao),
      (rotulo: 'Língua Portuguesa', filtro: (DiarioAula d) => d.disciplina == Disciplina.portugues),
      (rotulo: 'Matemática', filtro: (DiarioAula d) => d.disciplina == Disciplina.matematica),
    ];

    final busca = _busca.toLowerCase();
    final soEscolas = _multi['Escola'] ?? const <String>{};

    final filtrados = [
      for (final d in diarios)
        if (rapidos[_rapido].filtro(d) &&
            (soEscolas.isEmpty || soEscolas.contains(rede.escola(d.escolaId).nome)) &&
            (busca.isEmpty ||
                d.conteudo.toLowerCase().contains(busca) ||
                d.codigo.toLowerCase().contains(busca) ||
                d.professor.toLowerCase().contains(busca) ||
                d.disciplina.nome.toLowerCase().contains(busca)))
          d,
    ];

    switch (_ordenacao) {
      case 'Data mais antiga':
        filtrados.sort((a, b) => a.data.compareTo(b.data));
      case 'Disciplina (A-Z)':
        filtrados.sort((a, b) => a.disciplina.nome.compareTo(b.disciplina.nome));
      case 'Professor (A-Z)':
        filtrados.sort((a, b) => a.professor.compareTo(b.professor));
      case 'Código':
        filtrados.sort((a, b) => a.codigo.compareTo(b.codigo));
      case 'Data mais recente':
      default:
        filtrados.sort((a, b) => b.data.compareTo(a.data));
    }

    final turmaSelecionada = rede.turmas.firstWhere(
      (tm) => tm.id == (_turmaNotasId ?? rede.turmas.first.id),
      orElse: () => rede.turmas.first,
    );
    final alunosDaTurma = rede.alunosDaTurma(turmaSelecionada.id);

    return TelaPadrao(
      titulo: 'Diário de classe',
      subtitulo: 'Conteúdos, tarefas e notas · ${diarios.length} registros',
      passos: DiarioTela.passos,
      acoes: [
        OutlinedButton.icon(
          onPressed: () => context.go('/educacao/planos-aula'),
          icon: const Icon(Icons.edit_calendar_outlined, size: 18),
          label: Text('Planos de aula ($planosAprovados aprov.)'),
        ),
        OutlinedButton.icon(
          onPressed: () => setState(() => _modoNotas = !_modoNotas),
          icon: Icon(_modoNotas ? Icons.menu_book_outlined : Icons.score_outlined, size: 18),
          label: Text(_modoNotas ? 'Ver conteúdos' : 'Lançar notas em tabela'),
        ),
        FilledButton.icon(
          onPressed: () => _mostrarNovoRegistroModal(context, rede),
          icon: const Icon(Icons.add_rounded, size: 18),
          label: const Text('Nova aula'),
        ),
      ],
      filhos: [
        AlvoAjuda(
          id: 'indicadores',
          child: Grade(
            filhos: [
              CartaoIndicador(
                rotulo: 'Aulas registradas',
                valor: '${diarios.length}',
                detalhe: 'no bimestre atual',
                icone: Icons.edit_note_rounded,
                cor: Cores.primaria,
              ),
              CartaoIndicador(
                rotulo: 'Pendências de supervisão',
                valor: '$pendentes',
                detalhe: 'aguardando visto da gestão',
                icone: Icons.rule_folder_outlined,
                cor: pendentes > 0 ? Cores.alerta : Cores.sucesso,
              ),
              CartaoIndicador(
                rotulo: 'Turmas no diário online',
                valor: '${rede.turmas.length}',
                detalhe: '100% digital',
                icone: Icons.devices_rounded,
                cor: Cores.sucesso,
              ),
              CartaoIndicador(
                rotulo: 'Média geral da rede',
                valor: rede.mediaNotasRede == null ? '—' : Formato.decimal(rede.mediaNotasRede!),
                detalhe: 'fundamental',
                icone: Icons.auto_graph_rounded,
                cor: corMedia(rede.mediaNotasRede ?? 7.0),
              ),
            ],
          ),
        ),
        if (!_modoNotas) ...[
          AlvoAjuda(
            id: 'filtros',
            child: BarraFiltros(
              dica: 'Buscar conteúdo pedagógico, professor ou matéria',
              aoBuscar: (v) => setState(() => _busca = v),
              hoje: rede.hoje,
              rapidos: [for (final r in rapidos) FiltroRapido(r.rotulo)],
              rapidoAtual: _rapido,
              aoMudarRapido: (i) => setState(() => _rapido = i),
              grupos: [GrupoFiltro('Escola', escolas)],
              selecionados: _multi,
              aoMudarSelecionados: (m) => setState(() => _multi = m),
              opcoesOrdenacao: const [
                'Data mais recente',
                'Data mais antiga',
                'Disciplina (A-Z)',
                'Professor (A-Z)',
                'Código',
              ],
              ordenacaoAtual: _ordenacao,
              aoMudarOrdenacao: (o) => setState(() => _ordenacao = o),
              aoExportarExcel: () => _exportarDiarios(context, filtrados, rede, formato: 'Excel (CSV)'),
              aoExportarPdf: () => _exportarDiarios(context, filtrados, rede, formato: 'PDF'),
            ),
          ),
          AlvoAjuda(
            id: 'conteudo',
            child: ListaCartoes<DiarioAula>(
              itens: filtrados,
              vazio: const EstadoVazio(
                titulo: 'Nenhuma aula encontrada',
                texto: 'Ajuste os filtros de pesquisa ou registre uma nova aula.',
                icone: Icons.menu_book_outlined,
              ),
              cartao: (d) => CartaoItem(
                inicio: const CircleAvatar(
                  radius: 18,
                  backgroundColor: Cores.primariaSuave,
                  child: Icon(Icons.menu_book_rounded, color: Cores.primaria, size: 20),
                ),
                titulo: '${d.codigo} · ${d.disciplina.nome} · ${rede.turma(d.turmaId).nome}',
                subtitulo: '${rede.escola(d.escolaId).nome} · Prof.: ${d.professor} · ${Formato.data(d.data)}',
                alerta: d.pendenteSupervisao
                    ? (texto: 'Pendente supervisão', cor: Cores.alerta)
                    : null,
                explicacaoAlerta: d.pendenteSupervisao ? 'Esta aula precisa da validação da supervisão escolar.' : null,
                etiquetas: [
                  Etiqueta(d.disciplina.nome, cor: Cores.primaria),
                  if (d.tarefaCasa != null) const Etiqueta('Com tarefa de casa', cor: Cores.info),
                  if (d.pendenteSupervisao)
                    const Etiqueta('Aguardando visto', cor: Cores.alerta)
                  else
                    const Etiqueta('Validado', cor: Cores.sucesso),
                ],
                detalhe: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Conteúdo: ${d.conteudo}', style: t.bodyMedium),
                    if (d.tarefaCasa != null) ...[
                      const SizedBox(height: 2),
                      Text('Tarefa: ${d.tarefaCasa!}', style: t.bodySmall?.copyWith(color: Cores.textoFraco)),
                    ],
                  ],
                ),
                direita: d.pendenteSupervisao
                    ? FilledButton.tonalIcon(
                        onPressed: () {
                          setState(() {
                            _diariosMemoria = [
                              for (final item in diarios)
                                if (item.id == d.id)
                                  DiarioAula(
                                    id: item.id,
                                    escolaId: item.escolaId,
                                    turmaId: item.turmaId,
                                    disciplina: item.disciplina,
                                    data: item.data,
                                    conteudo: item.conteudo,
                                    professor: item.professor,
                                    tarefaCasa: item.tarefaCasa,
                                    pendenteSupervisao: false,
                                  )
                                else
                                  item,
                            ];
                          });
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Visto da supervisão escolar emitido com sucesso.')),
                          );
                        },
                        icon: const Icon(Icons.check_rounded, size: 16),
                        label: const Text('Aprovar visto'),
                      )
                    : null,
              ),
            ),
          ),
        ] else ...[
          AlvoAjuda(
            id: 'conteudo',
            child: Secao(
              titulo: 'Lançamento de notas bimestrais em sequência',
              subtitulo: 'Turma: ${turmaSelecionada.nome} · ${rede.escola(turmaSelecionada.escolaId).nome}',
              acao: DropdownButton<String>(
                value: turmaSelecionada.id,
                items: [
                  for (final tm in rede.turmas)
                    DropdownMenuItem(value: tm.id, child: Text('${tm.nome} (${rede.escola(tm.escolaId).nome})')),
                ],
                onChanged: (id) {
                  if (id != null) setState(() => _turmaNotasId = id);
                },
              ),
              child: TabelaDados<Aluno>(
                colunas: [
                  ColunaTabela('Aluno', (a) => Text(a.nome, style: const TextStyle(fontWeight: FontWeight.w600)), flex: 3),
                  ColunaTabela('Frequência', (a) => Etiqueta(Formato.porcento(a.frequencia), cor: corFrequencia(a.frequencia))),
                  ColunaTabela('Média atual', (a) => Text(a.media == null ? '—' : Formato.decimal(a.media!), style: TextStyle(fontWeight: FontWeight.w700, color: a.media != null ? corMedia(a.media!) : Cores.texto))),
                  ColunaTabela('Nota do bimestre', (a) => Container(width: 80, padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4), decoration: BoxDecoration(color: Cores.fundo, borderRadius: BorderRadius.circular(Raio.p)), child: Text(a.media == null ? '7,5' : Formato.decimal((a.media! + .2).clamp(0, 10)), textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.w700))), flex: 2, alinharDireita: true),
                ],
                linhas: alunosDaTurma,
              ),
            ),
          ),
        ],
      ],
    );
  }

  void _exportarDiarios(
    BuildContext context,
    List<DiarioAula> lista,
    RedeEducacao rede, {
    required String formato,
  }) {
    final pendentes = lista.where((d) => d.pendenteSupervisao).length;
    final validadas = lista.length - pendentes;
    mostrarPreviaExportacaoModal(
      context,
      titulo: 'Diário de Classe - Conteúdos e Aulas',
      subtitulo: 'Aulas e registros pedagógicos (${lista.length} registros) · Formato: $formato',
      colunas: const [
        'Código',
        'Data',
        'Disciplina',
        'Turma',
        'Escola',
        'Professor',
        'Supervisão',
        'Conteúdo',
      ],
      linhas: [
        for (final d in lista)
          [
            d.codigo,
            Formato.data(d.data),
            d.disciplina.nome,
            rede.turma(d.turmaId).nome,
            rede.escola(d.escolaId).nome,
            d.professor,
            d.pendenteSupervisao ? 'Pendente' : 'Validado',
            d.conteudo,
          ],
      ],
      leituraResumo: 'Total de $validadas aulas validadas e $pendentes aguardando visto da supervisão.',
      aoBaixarExcel: () {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Planilha Excel do Diário de Classe gerada com sucesso.')),
        );
      },
      aoBaixarPdf: () {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Relatório PDF do Diário de Classe baixado com sucesso.')),
        );
      },
    );
  }

  void _mostrarNovoRegistroModal(BuildContext context, RedeEducacao rede) {
    final conteudoCtrl = TextEditingController();
    final tarefaCtrl = TextEditingController();
    var disc = Disciplina.portugues;
    var turmaId = rede.turmas.first.id;

    mostrarModal(
      context,
      titulo: 'Novo lançamento no diário',
      subtitulo: 'Registro pedagógico de conteúdo e tarefa',
      conteudo: (ctx) => StatefulBuilder(
        builder: (ctx, setMState) => SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              DropdownButtonFormField<String>(
                initialValue: turmaId,
                decoration: const InputDecoration(labelText: 'Turma', border: OutlineInputBorder()),
                items: [
                  for (final tm in rede.turmas)
                    DropdownMenuItem(value: tm.id, child: Text('${tm.nome} (${rede.escola(tm.escolaId).nome})')),
                ],
                onChanged: (v) {
                  if (v != null) setMState(() => turmaId = v);
                },
              ),
              const SizedBox(height: Espaco.m),
              DropdownButtonFormField<Disciplina>(
                initialValue: disc,
                decoration: const InputDecoration(labelText: 'Disciplina', border: OutlineInputBorder()),
                items: [
                  for (final d in Disciplina.values)
                    DropdownMenuItem(value: d, child: Text(d.nome)),
                ],
                onChanged: (v) {
                  if (v != null) setMState(() => disc = v);
                },
              ),
              const SizedBox(height: Espaco.m),
              TextField(
                controller: conteudoCtrl,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Conteúdo ministrado em sala',
                  hintText: 'Habilidades trabalhadas e resumo da aula...',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: Espaco.m),
              TextField(
                controller: tarefaCtrl,
                decoration: const InputDecoration(
                  labelText: 'Tarefa de casa (opcional)',
                  hintText: 'Páginas ou exercícios solicitados...',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: Espaco.g),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: () => Navigator.of(ctx).pop(),
                    child: const Text('Cancelar'),
                  ),
                  const SizedBox(width: Espaco.m),
                  FilledButton.icon(
                    onPressed: () {
                      final c = conteudoCtrl.text.trim();
                      if (c.isNotEmpty) {
                        final tm = rede.turma(turmaId);
                        setState(() {
                          _diariosMemoria = [
                            DiarioAula(
                              id: 'd-novo-${DateTime.now().millisecondsSinceEpoch}',
                              escolaId: tm.escolaId,
                              turmaId: tm.id,
                              disciplina: disc,
                              data: rede.hoje,
                              conteudo: c,
                              professor: tm.professor,
                              tarefaCasa: tarefaCtrl.text.trim().isEmpty ? null : tarefaCtrl.text.trim(),
                            ),
                            ...(_diariosMemoria ?? const []),
                          ];
                        });
                        Navigator.of(ctx).pop();
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Aula registrada no diário de classe.')),
                        );
                      }
                    },
                    icon: const Icon(Icons.check_rounded, size: 18),
                    label: const Text('Salvar no diário'),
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
