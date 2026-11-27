import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nucleo_ui/nucleo_ui.dart';

import '../dados/escopo.dart';
import '../dados/pessoas_demo.dart';
import '../dominio/pessoas.dart';
import '../widgets/colunas_grade_extra.dart';
import '../widgets/comum.dart';
import '../widgets/novo_profissional_modal.dart';

/// 020 · Professores e lotação: perfil docente, carga horária, acúmulo de cargo e sugestão automática.
class ProfessoresTela extends ConsumerStatefulWidget {
  const ProfessoresTela({super.key});

  static const passos = [
    PassoAjuda(
      titulo: 'Professores e lotação',
      texto: 'Gerencie docentes e equipe de apoio por unidade escolar, conferindo carga horária, turmas atribuídas e acúmulo legal de cargos.',
    ),
    PassoAjuda(alvo: 'resumo', titulo: 'Quadro da rede', texto: 'Total de servidores ativos, horas disponíveis para aulas e pendências de acúmulo.'),
    PassoAjuda(alvo: 'sugerir', titulo: 'Sugestão automática', texto: 'O sistema cruza turmas abertas com docentes compatíveis que têm horas livres pela ordem de pontuação.'),
    PassoAjuda(alvo: 'lista', titulo: 'Lista e painel 3D', texto: 'Toque num servidor à esquerda para ver o medidor 3D de alocação horária e o detalhamento ao lado.'),
  ];

  @override
  ConsumerState<ProfessoresTela> createState() => _ProfessoresTelaState();
}

class _ProfessoresTelaState extends ConsumerState<ProfessoresTela> {
  int _rapido = 0;
  String _busca = '';
  String _ordenacao = 'Pontuação (maior)';
  Map<String, Set<String>> _multi = {};
  String? _selecionadoId;

  @override
  Widget build(BuildContext context) {
    final servidores = ref.watch(professoresProvider);
    final vagas = ref.watch(atribuicaoProvider);
    final escolasSel = _multi['Escola'] ?? const <String>{};
    final vinculosSel = _multi['Vínculo'] ?? const <String>{};
    final q = _busca.trim().toLowerCase();

    final filtrados = [
      for (final s in servidores)
        if ((_rapido == 0 ||
                (_rapido == 1 && s.docente) ||
                (_rapido == 2 && !s.docente) ||
                (_rapido == 3 && s.possuiAlerta)) &&
            (escolasSel.isEmpty || escolasSel.contains(s.escolaNome)) &&
            (vinculosSel.isEmpty || vinculosSel.contains(s.vinculo.rotulo)) &&
            (q.isEmpty ||
                s.nome.toLowerCase().contains(q) ||
                s.codigo.toLowerCase().contains(q) ||
                s.disciplina.toLowerCase().contains(q)))
          s,
    ];

    if (_ordenacao == 'Nome (A-Z)') {
      filtrados.sort((a, b) => a.nome.compareTo(b.nome));
    } else if (_ordenacao == 'Horas disponíveis') {
      filtrados.sort((a, b) => b.horasDisponiveis.compareTo(a.horasDisponiveis));
    } else {
      filtrados.sort((a, b) => b.pontuacao.compareTo(a.pontuacao));
    }

    final ativo = filtrados.isEmpty
        ? servidores.first
        : filtrados.firstWhere((s) => s.id == _selecionadoId, orElse: () => filtrados.first);
    final sugestoes = sugerirLotacaoAutomatica(servidores, vagas);
    final horasLivresTotal = servidores.fold(0, (a, s) => a + s.horasDisponiveis);
    final pendAcumulo = servidores.where((s) => s.statusAcumulo == 'Análise pendente').length;

    return TelaPadrao(
      titulo: 'Professores e lotação',
      subtitulo: '${servidores.length} servidores lotados · docentes, apoio e acúmulo de cargo',
      passos: ProfessoresTela.passos,
      acoes: [
        if (ref.watch(escopoProvider).podeGerenciarLotacao)
          OutlinedButton.icon(
            onPressed: () => mostrarNovoProfissionalModal(context, ref),
            icon: const Icon(Icons.person_add_alt_1_rounded, size: 18),
            label: const Text('Novo profissional'),
          ),
        AlvoAjuda(
          id: 'sugerir',
          child: FilledButton.icon(
            onPressed: () => _abrirSugestoesLotacao(context, sugestoes, servidores, vagas),
            icon: const Icon(Icons.auto_fix_high_rounded, size: 18),
            label: Text('Sugerir lotação (${sugestoes.length})'),
          ),
        ),
      ],
      filhos: [
        AlvoAjuda(
          id: 'resumo',
          child: Grade(
            filhos: [
              CartaoIndicador(rotulo: 'Servidores ativos', valor: Formato.inteiro(servidores.length), detalhe: '${servidores.where((s) => s.docente).length} docentes em regência', icone: Icons.badge_outlined, cor: Cores.primaria),
              CartaoIndicador(rotulo: 'Horas livres na rede', valor: '${horasLivresTotal}h', detalhe: 'disponíveis para atribuição', icone: Icons.schedule_rounded, cor: Cores.info),
              CartaoIndicador(rotulo: 'Sugestões automáticas', valor: '${sugestoes.length}', detalhe: 'encaixes compatíveis', icone: Icons.auto_awesome_outlined, cor: Cores.sucesso),
              CartaoIndicador(rotulo: 'Acúmulo a revisar', valor: '$pendAcumulo', detalhe: 'compatibilidade horária', icone: Icons.rule_folder_outlined, cor: pendAcumulo > 0 ? Cores.alerta : Cores.sucesso),
            ],
          ),
        ),
        BlocoLeituraIA(
          resumo: '${sugestoes.length == 1 ? 'Foi identificado' : 'Foram identificados'} ${Formato.plural(sugestoes.length, 'encaixe automático', 'encaixes automáticos')} entre turmas sem professor e docentes com carga livre compatível. '
              'Há ${Formato.plural(pendAcumulo, 'registro')} de acúmulo de cargo aguardando conferência de compatibilidade horária.',
          nivel: pendAcumulo > 0 ? NivelLeituraIA.medio : NivelLeituraIA.baixo,
        ),
        AlvoAjuda(
          id: 'filtros',
          child: BarraFiltros(
            dica: 'Buscar servidor, matrícula ou disciplina',
            aoBuscar: (v) => setState(() => _busca = v),
            rapidos: const [FiltroRapido('Todos'), FiltroRapido('Docentes'), FiltroRapido('Não docentes'), FiltroRapido('Com alerta')],
            rapidoAtual: _rapido,
            aoMudarRapido: (i) => setState(() => _rapido = i),
            grupos: [
              GrupoFiltro('Escola', {for (final s in servidores) s.escolaNome}.toList()..sort()),
              GrupoFiltro('Vínculo', [for (final v in VinculoFuncional.values) v.rotulo]),
            ],
            selecionados: _multi,
            aoMudarSelecionados: (m) => setState(() => _multi = m),
            opcoesOrdenacao: const ['Pontuação (maior)', 'Horas disponíveis', 'Nome (A-Z)'],
            ordenacaoAtual: _ordenacao,
            aoMudarOrdenacao: (o) => setState(() => _ordenacao = o),
            aoExportarExcel: () => _exportar(context, filtrados, 'Excel'),
            aoExportarPdf: () => _exportar(context, filtrados, 'PDF'),
          ),
        ),
        AlvoAjuda(
          id: 'lista',
          child: VisaoDados<ProfessorServidor>(
            titulo: 'Quadro de Professores e Lotação',
            itens: filtrados,
            colunas: colunasProfessores(),
            chaveItem: (s) => s.id,
            aoTocarItem: (s) => setState(() => _selecionadoId = s.id),
            construtorCartoes: (context, itens) => SplitDetalhe(
              flexLista: 5,
              flexDetalhe: 5,
              lista: ListaCartoes<ProfessorServidor>(
                itens: itens,
                vazio: const EstadoVazio(titulo: 'Nenhum servidor', texto: 'Altere os filtros para visualizar o quadro.'),
                cartao: (s) => CartaoItem(
                  inicio: Iniciais(s.nome, cor: ativo.id == s.id ? Cores.primaria : Cores.info),
                  titulo: s.nome,
                  subtitulo: '${s.cargo} · ${s.escolaNome}',
                  alerta: s.statusAcumulo == 'Análise pendente'
                      ? (texto: 'Acúmulo pendente', cor: Cores.alerta)
                      : (s.horasDisponiveis >= 10 ? (texto: '${s.horasDisponiveis}h livres', cor: Cores.info) : null),
                  explicacaoAlerta: s.statusAcumulo == 'Análise pendente'
                      ? 'Docente declarou outro vínculo; conferir compatibilidade de horários.'
                      : 'Professor possui carga horária contratada disponível para nova turma.',
                  etiquetas: [
                    Etiqueta(s.codigo, cor: Cores.primaria),
                    Etiqueta(s.vinculo.rotulo, cor: Cores.textoSuave),
                  ],
                  direita: Text('${s.cargaAlocada}/${s.cargaContratada}h', style: const TextStyle(fontWeight: FontWeight.w700)),
                  onTap: () => setState(() => _selecionadoId = s.id),
                ),
              ),
              detalhe: _PainelDetalheServidor(
                servidor: ativo,
                aoRegularizarAcumulo: () => ref.read(professoresProvider.notifier).regularizarAcumulo(ativo.id),
              ),
            ),
          ),
        ),
      ],
    );
  }

  void _abrirSugestoesLotacao(
    BuildContext context,
    List<SugestaoLotacao> sugestoes,
    List<ProfessorServidor> servidores,
    List<TurmaVagaAtribuicao> vagas,
  ) {
    mostrarModal<void>(
      context,
      titulo: 'Sugestão automática de lotação',
      subtitulo: 'Ordenado por pontuação e habilitação compatível',
      conteudo: (_) => sugestoes.isEmpty
          ? const EstadoVazio(titulo: 'Tudo lotado', texto: 'Nenhuma turma aberta compatível no momento.')
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final sug in sugestoes) ...[
                  Builder(
                    builder: (_) {
                      final serv = servidores.firstWhere((e) => e.id == sug.servidorId);
                      final vaga = vagas.firstWhere((e) => e.id == sug.turmaId);
                      return Superficie(
                        padding: const EdgeInsets.all(Espaco.m),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('${vaga.escolaNome} · ${vaga.turma} (${vaga.disciplina})', style: const TextStyle(fontWeight: FontWeight.w700)),
                                  Text(sug.motivo),
                                ],
                              ),
                            ),
                            FilledButton(
                              onPressed: () {
                                ref.read(atribuicaoProvider.notifier).atribuir(vaga.id, serv.nome);
                                ref.read(professoresProvider.notifier).aplicarAlocacao(serv.id, '${vaga.turma} (${vaga.disciplina})', vaga.aulasSemanais);
                                Navigator.of(context).pop();
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(content: Text('${vaga.turma} atribuída automaticamente para ${serv.nome}!')),
                                );
                              },
                              child: const Text('Aplicar'),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: Espaco.p),
                ],
              ],
            ),
    );
  }

  void _exportar(BuildContext context, List<ProfessorServidor> itens, String formato) {
    mostrarPreviaExportacaoModal(
      context,
      titulo: 'Quadro de Professores e Lotação',
      subtitulo: '${itens.length} servidores · Formato: $formato',
      colunas: const ['Matrícula', 'Nome', 'Cargo', 'Escola', 'Carga', 'Pontuação'],
      linhas: [
        for (final s in itens) [s.codigo, s.nome, s.cargo, s.escolaNome, '${s.cargaAlocada}/${s.cargaContratada}h', Formato.decimal(s.pontuacao)],
      ],
    );
  }
}

class _PainelDetalheServidor extends StatelessWidget {
  const _PainelDetalheServidor({required this.servidor, required this.aoRegularizarAcumulo});
  final ProfessorServidor servidor;
  final VoidCallback aoRegularizarAcumulo;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Superficie(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(servidor.nome, style: t.titleLarge),
                    Text('${servidor.cargo} · ${servidor.escolaNome}', style: t.bodySmall),
                    const SizedBox(height: Espaco.p),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        Etiqueta('${Formato.decimal(servidor.pontuacao)} pontos', cor: Cores.primaria),
                        Etiqueta('${servidor.tempoServicoAnos} anos de rede', cor: Cores.sucesso),
                        Etiqueta('${servidor.titulos} títulos', cor: Cores.inclusao),
                      ],
                    ),
                  ],
                ),
              ),
              Medidor3D(
                valor: servidor.taxaAlocacao,
                rotulo: 'Carga Alocada',
                subtitulo: '${servidor.cargaAlocada}h de ${servidor.cargaContratada}h',
                cor: servidor.horasDisponiveis > 0 ? Cores.info : Cores.sucesso,
                tamanho: 100,
              ),
            ],
          ),
          const SizedBox(height: Espaco.g),
          Text('Turmas e setores atribuídos', style: t.titleMedium),
          const SizedBox(height: Espaco.p),
          Wrap(
            spacing: Espaco.p,
            runSpacing: Espaco.p,
            children: [
              for (final turma in servidor.turmasAtribuidas) Etiqueta(turma, cor: Cores.primaria, icone: Icons.class_outlined),
            ],
          ),
          const SizedBox(height: Espaco.g),
          Text('Acúmulo de cargo (art. 37 XVI CF)', style: t.titleMedium),
          const SizedBox(height: Espaco.p),
          if (servidor.statusAcumulo == 'Análise pendente')
            Aviso(
              titulo: 'Acúmulo em análise: ${servidor.acumuloCargo ?? ''}',
              texto: 'Conferir declaração de horário do segundo vínculo para homologar a lotação.',
              cor: Cores.alerta,
              acao: FilledButton(onPressed: aoRegularizarAcumulo, child: const Text('Homologar')),
            )
          else
            Container(
              padding: const EdgeInsets.all(Espaco.m),
              decoration: BoxDecoration(color: Cores.fundo, borderRadius: BorderRadius.circular(Raio.m)),
              child: Text(
                servidor.acumuloCargo == null
                    ? 'Sem acúmulo declarado. Carga integral exclusiva na rede municipal.'
                    : '${servidor.acumuloCargo} · Situação: ${servidor.statusAcumulo}',
              ),
            ),
        ],
      ),
    );
  }
}
