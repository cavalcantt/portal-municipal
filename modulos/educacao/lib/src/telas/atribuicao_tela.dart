import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nucleo_ui/nucleo_ui.dart';

import '../dados/pessoas_demo.dart';
import '../dominio/pessoas.dart';

/// 021 · Atribuição de aulas e substituição de suporte pedagógico por pontuação.
class AtribuicaoTela extends ConsumerStatefulWidget {
  const AtribuicaoTela({super.key});

  static const passos = [
    PassoAjuda(
      titulo: 'Atribuição de aulas e substituições',
      texto: 'Distribua turmas abertas e substituições de suporte pedagógico seguindo a classificação automática por pontuação dos docentes.',
    ),
    PassoAjuda(alvo: 'trilha', titulo: 'Etapas da atribuição', texto: 'Acompanhe em que fase o processo anual de atribuição se encontra.'),
    PassoAjuda(alvo: 'modo', titulo: 'Regulares ou substituições', texto: 'Alterne entre atribuição de classes/turmas e substituições temporárias ou HTPC.'),
    PassoAjuda(alvo: 'lista', titulo: 'Classificação e termo QR', texto: 'Atribua a turma ao primeiro colocado disponível e gere imediatamente o Termo de Atribuição com QR Code.'),
  ];

  @override
  ConsumerState<AtribuicaoTela> createState() => _AtribuicaoTelaState();
}

class _AtribuicaoTelaState extends ConsumerState<AtribuicaoTela> {
  int _aba = 0;
  int _rapido = 0;
  String _busca = '';
  Map<String, Set<String>> _multi = {};

  @override
  Widget build(BuildContext context) {
    final vagas = ref.watch(atribuicaoProvider);
    final professores = classificarPorPontuacao(ref.watch(professoresProvider).where((p) => p.docente || _aba == 1).toList());
    final escolasSel = _multi['Escola'] ?? const <String>{};
    final q = _busca.trim().toLowerCase();

    final filtradas = [
      for (final v in vagas)
        if ((_aba == 0 ? !v.substituicao : v.substituicao) &&
            (_rapido == 0 || (_rapido == 1 && v.aberta) || (_rapido == 2 && !v.aberta)) &&
            (escolasSel.isEmpty || escolasSel.contains(v.escolaNome)) &&
            (q.isEmpty || v.turma.toLowerCase().contains(q) || v.disciplina.toLowerCase().contains(q) || v.escolaNome.toLowerCase().contains(q)))
          v,
    ];

    final abertas = vagas.where((v) => v.aberta).length;

    return TelaPadrao(
      titulo: 'Atribuição de aulas e substituições',
      subtitulo: 'Classificação automática por pontuação, aulas livres e suporte pedagógico',
      passos: AtribuicaoTela.passos,
      filhos: [
        const AlvoAjuda(
          id: 'trilha',
          child: TrilhaEtapas(
            etapas: [
              EtapaTrilha(titulo: 'Inscrição e títulos', subtitulo: 'Validados', situacao: SituacaoEtapa.concluida, data: 'Concluída'),
              EtapaTrilha(titulo: 'Classificação', subtitulo: 'Pontuação calculada', situacao: SituacaoEtapa.concluida, data: 'Homologada'),
              EtapaTrilha(titulo: 'Sessão de atribuição', subtitulo: 'Em andamento', situacao: SituacaoEtapa.atual, data: 'Hoje'),
              EtapaTrilha(titulo: 'Termo e posse', subtitulo: 'QR Code oficial', situacao: SituacaoEtapa.pendente),
            ],
          ),
        ),
        Grade(
          filhos: [
            CartaoIndicador(rotulo: 'Blocos em aberto', valor: '$abertas', detalhe: 'prontos para atribuir', icone: Icons.assignment_late_outlined, cor: abertas > 0 ? Cores.alerta : Cores.sucesso),
            CartaoIndicador(rotulo: 'Turmas atribuídas', valor: '${vagas.length - abertas}', detalhe: 'com termo emitido', icone: Icons.task_alt_rounded, cor: Cores.sucesso),
            CartaoIndicador(rotulo: 'Docentes classificados', valor: '${professores.length}', detalhe: 'ranking ativo', icone: Icons.format_list_numbered_rounded, cor: Cores.primaria),
          ],
        ),
        AlvoAjuda(
          id: 'modo',
          child: SeletorCapsulaFluida<int>(
            valorSelecionado: _aba,
            itens: [
              ItemCapsula(valor: 0, rotulo: 'Classes e Turmas', icone: Icons.class_outlined, badge: '${vagas.where((v) => !v.substituicao).length}'),
              ItemCapsula(valor: 1, rotulo: 'Substituições e HTPC', icone: Icons.swap_horiz_rounded, badge: '${vagas.where((v) => v.substituicao).length}'),
            ],
            aoMudar: (v) => setState(() => _aba = v),
          ),
        ),
        BarraFiltros(
          dica: 'Buscar escola, turma ou disciplina',
          aoBuscar: (v) => setState(() => _busca = v),
          rapidos: const [FiltroRapido('Todas'), FiltroRapido('Em aberto'), FiltroRapido('Atribuídas')],
          rapidoAtual: _rapido,
          aoMudarRapido: (i) => setState(() => _rapido = i),
          grupos: [GrupoFiltro('Escola', {for (final v in vagas) v.escolaNome}.toList()..sort())],
          selecionados: _multi,
          aoMudarSelecionados: (m) => setState(() => _multi = m),
          aoExportarExcel: () => _exportar(context, filtradas),
          aoExportarPdf: () => _exportar(context, filtradas),
        ),
        AlvoAjuda(
          id: 'lista',
          child: SplitDetalhe(
            flexLista: 6,
            flexDetalhe: 4,
            lista: ListaCartoes<TurmaVagaAtribuicao>(
              itens: filtradas,
              vazio: const EstadoVazio(titulo: 'Nenhuma vaga nesta visão', texto: 'Troque o filtro ou alterne entre classes e substituições.'),
              cartao: (v) => CartaoItem(
                inicio: Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: (v.aberta ? Cores.alerta : Cores.sucesso).withValues(alpha: .12),
                    borderRadius: BorderRadius.circular(Raio.m),
                  ),
                  child: Icon(v.substituicao ? Icons.swap_horiz_rounded : Icons.school_outlined, color: v.aberta ? Cores.alerta : Cores.sucesso),
                ),
                titulo: '${v.turma} · ${v.disciplina}',
                subtitulo: '${v.escolaNome} · ${v.aulasSemanais} aulas/sem · ${v.turno}'
                    '${v.motivoSubstituicao != null ? '\nMotivo: ${v.motivoSubstituicao}' : ''}',
                alerta: v.aberta ? (texto: 'Sem docente', cor: Cores.alerta) : null,
                explicacaoAlerta: 'Bloco de aulas aguardando escolha na sessão de atribuição.',
                etiquetas: [
                  Etiqueta(v.codigo, cor: Cores.primaria),
                  if (v.atribuidaPara != null) Etiqueta('Atribuída: ${v.atribuidaPara}', cor: Cores.sucesso),
                ],
                direita: v.aberta
                    ? FilledButton(
                        onPressed: () => _atribuirComRanking(context, v, professores),
                        child: const Text('Atribuir'),
                      )
                    : OutlinedButton.icon(
                        onPressed: () => _abrirTermo(context, v),
                        icon: const Icon(Icons.qr_code_2_rounded, size: 18),
                        label: const Text('Termo'),
                      ),
              ),
            ),
            detalhe: Superficie(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text('Classificação automática (Pontuação)', style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: Espaco.p),
                  for (final (idx, p) in professores.indexed) ...[
                    Material(
                      color: Colors.transparent,
                      child: ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: CircleAvatar(
                          backgroundColor: Cores.primariaSuave,
                          child: Text('${idx + 1}º', style: const TextStyle(fontWeight: FontWeight.w800, color: Cores.primaria)),
                        ),
                        title: Text(p.nome, style: const TextStyle(fontWeight: FontWeight.w600)),
                        subtitle: Text('${p.disciplina} · ${p.horasDisponiveis}h livres'),
                        trailing: Etiqueta('${Formato.decimal(p.pontuacao)} pts', cor: Cores.primaria),
                      ),
                    ),
                    if (idx < professores.length - 1) const Divider(height: 1),
                  ],
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  void _atribuirComRanking(BuildContext context, TurmaVagaAtribuicao vaga, List<ProfessorServidor> ranking) {
    final preferido = ranking.firstWhere(
      (p) => p.disciplina == vaga.disciplina || p.disciplina == 'Polivalente',
      orElse: () => ranking.first,
    );
    var escolhido = preferido;
    mostrarModal<void>(
      context,
      titulo: 'Atribuir ${vaga.turma} (${vaga.disciplina})',
      subtitulo: '${vaga.escolaNome} · ${vaga.aulasSemanais} aulas semanais',
      conteudo: (ctx) => StatefulBuilder(
        builder: (ctx, setM) => DropdownButtonFormField<ProfessorServidor>(
          initialValue: escolhido,
          decoration: const InputDecoration(labelText: 'Docente selecionado pela pontuação'),
          items: [
            for (final (i, p) in ranking.indexed)
              DropdownMenuItem(value: p, child: Text('${i + 1}º ${p.nome} (${Formato.decimal(p.pontuacao)} pts)')),
          ],
          onChanged: (v) => setM(() => escolhido = v ?? escolhido),
        ),
      ),
      acoes: (ctx) => [
        TextButton(onPressed: () => Navigator.of(ctx).pop(), child: const Text('Cancelar')),
        FilledButton(
          onPressed: () {
            ref.read(atribuicaoProvider.notifier).atribuir(vaga.id, escolhido.nome);
            ref.read(professoresProvider.notifier).aplicarAlocacao(escolhido.id, '${vaga.turma} (${vaga.disciplina})', vaga.aulasSemanais);
            Navigator.of(ctx).pop();
            _abrirTermo(context, vaga.copyWith(atribuidaPara: escolhido.nome));
          },
          child: const Text('Confirmar e gerar Termo'),
        ),
      ],
    );
  }

  void _abrirTermo(BuildContext context, TurmaVagaAtribuicao v) {
    mostrarComprovanteOficialModal(
      context,
      titulo: 'Termo de Atribuição de Aulas',
      subtitulo: '${v.codigo} · ${v.escolaNome}',
      codigoValidacao: 'AUR-ATR-${v.codigo}',
      campos: [
        (rotulo: 'Docente atribuído', valor: v.atribuidaPara ?? 'A definir'),
        (rotulo: 'Unidade escolar', valor: v.escolaNome),
        (rotulo: 'Turma / Bloco', valor: '${v.turma} · ${v.disciplina}'),
        (rotulo: 'Carga semanal', valor: '${v.aulasSemanais} aulas (${v.turno})'),
      ],
      resumoIA: 'Pontuação conferida e compatibilidade horária validada sem choque de turnos.',
    );
  }

  void _exportar(BuildContext context, List<TurmaVagaAtribuicao> lista) {
    mostrarPreviaExportacaoModal(
      context,
      titulo: 'Edital e Atribuição de Aulas',
      subtitulo: '${lista.length} blocos listados',
      colunas: const ['Código', 'Escola', 'Turma', 'Disciplina', 'Aulas', 'Situação'],
      linhas: [
        for (final v in lista) [v.codigo, v.escolaNome, v.turma, v.disciplina, '${v.aulasSemanais}h', v.atribuidaPara ?? 'Em aberto'],
      ],
    );
  }
}
