import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nucleo/nucleo.dart';
import 'package:nucleo_ui/nucleo_ui.dart';

import '../dados/escopo.dart';
import '../dados/plano_aula_demo.dart';
import '../dominio/plano_aula.dart';

/// 042 · Planejamento semanal com busca BNCC, adaptações PEI e fluxo de aprovação.
class PlanoAulaTela extends ConsumerStatefulWidget {
  const PlanoAulaTela({super.key});

  static const passos = [
    PassoAjuda(
      titulo: 'Plano de aula e BNCC',
      texto: 'Planeje a semana com habilidades BNCC, adaptação automática para alunos com PEI e envio para aprovação da coordenação.',
    ),
    PassoAjuda(alvo: 'novo', titulo: 'Cadastro em passos', texto: 'Use o Preenchimento rápido para sugerir habilidades BNCC pelo componente.'),
    PassoAjuda(alvo: 'lista', titulo: 'Trilha de aprovação', texto: 'Planos aprovados aparecem direto no Diário de classe como conteúdo previsto.'),
  ];

  @override
  ConsumerState<PlanoAulaTela> createState() => _PlanoAulaTelaState();
}

class _PlanoAulaTelaState extends ConsumerState<PlanoAulaTela> {
  int _rapido = 0;
  String _busca = '';

  @override
  Widget build(BuildContext context) {
    final escopo = ref.watch(escopoProvider);
    final planos = ref.watch(planosAulaProvider);
    final q = _busca.trim().toLowerCase();

    final visiveis = [
      for (final p in planos)
        if (!escopo.filtradoPorUnidade ||
            p.escolaNome.toLowerCase().contains((escopo.unidadeAtiva ?? '').toLowerCase()) ||
            escopo.redeVisivel.escolas.any((e) => e.nome == p.escolaNome))
          p,
    ];

    final filtrados = [
      for (final p in visiveis)
        if ((_rapido == 0 ||
                (_rapido == 1 && p.status == StatusPlanoAula.aguardandoAprovacao) ||
                (_rapido == 2 && p.status == StatusPlanoAula.aprovado) ||
                (_rapido == 3 && p.status == StatusPlanoAula.devolvido)) &&
            (q.isEmpty ||
                p.conteudo.toLowerCase().contains(q) ||
                p.componente.toLowerCase().contains(q) ||
                p.bncc.any((b) => b.toLowerCase().contains(q))))
          p,
    ];

    final aguardando = visiveis.where((p) => p.status == StatusPlanoAula.aguardandoAprovacao).length;
    final aprovados = visiveis.where((p) => p.status == StatusPlanoAula.aprovado).length;

    return TelaPadrao(
      titulo: 'Plano de aula',
      subtitulo: 'Planejamento semanal com BNCC, adaptações PEI e aprovação da coordenação',
      passos: PlanoAulaTela.passos,
      acoes: [
        AlvoAjuda(
          id: 'novo',
          child: FilledButton.icon(
            onPressed: () => _novoPlano(context),
            icon: const Icon(Icons.add_rounded, size: 18),
            label: const Text('Novo plano de aula'),
          ),
        ),
      ],
      filhos: [
        Grade(
          filhos: [
            CartaoIndicador(rotulo: 'Planos na semana', valor: '${visiveis.length}', detalhe: 'vinculados ao Diário', icone: Icons.edit_calendar_outlined, cor: Cores.primaria),
            CartaoIndicador(rotulo: 'Aguardando aprovação', valor: '$aguardando', detalhe: 'pendentes na coordenação', icone: Icons.hourglass_bottom_rounded, cor: aguardando > 0 ? Cores.alerta : Cores.sucesso),
            CartaoIndicador(rotulo: 'Aprovados', valor: '$aprovados', detalhe: 'prontos para o Diário', icone: Icons.verified_outlined, cor: Cores.sucesso),
          ],
        ),
        BarraFiltros(
          dica: 'Buscar por conteúdo, componente ou código BNCC',
          aoBuscar: (v) => setState(() => _busca = v),
          rapidos: const [
            FiltroRapido('Todos'),
            FiltroRapido('Aguardando'),
            FiltroRapido('Aprovados'),
            FiltroRapido('Devolvidos'),
          ],
          rapidoAtual: _rapido,
          aoMudarRapido: (i) => setState(() => _rapido = i),
        ),
        AlvoAjuda(
          id: 'lista',
          child: ListaCartoes<PlanoAula>(
            itens: filtrados,
            vazio: const EstadoVazio(titulo: 'Nenhum plano encontrado', texto: 'Crie um novo plano de aula semanal.'),
            cartao: (p) {
              SituacaoEtapa st(int idx) => idx < p.status.etapa
                  ? SituacaoEtapa.concluida
                  : (idx == p.status.etapa ? SituacaoEtapa.atual : SituacaoEtapa.pendente);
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
                              Text('${p.componente} · ${p.turmaNome} (${p.semana})', style: Theme.of(context).textTheme.titleMedium),
                              Text('${p.escolaNome} · ${p.professorNome}', style: Theme.of(context).textTheme.bodySmall),
                            ],
                          ),
                        ),
                        if (p.status == StatusPlanoAula.aguardandoAprovacao)
                          const EtiquetaAlerta('Aguardando aprovação', cor: Cores.alerta)
                        else
                          Etiqueta(p.status.rotulo, cor: p.status.cor),
                      ],
                    ),
                    const SizedBox(height: Espaco.p),
                    Text('Conteúdo: ${p.conteudo}'),
                    const SizedBox(height: Espaco.p),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        for (final b in p.bncc) Etiqueta(b, cor: Cores.info),
                        if (p.adaptacaoPei.isNotEmpty)
                          Etiqueta('Adaptação PEI: ${p.adaptacaoPei}', cor: Cores.inclusao, icone: Icons.diversity_1_outlined),
                      ],
                    ),
                    if (p.comentarioCoordenacao.isNotEmpty) ...[
                      const SizedBox(height: Espaco.p),
                      Aviso(titulo: 'Comentário da coordenação', texto: p.comentarioCoordenacao, cor: Cores.perigo),
                    ],
                    const SizedBox(height: Espaco.m),
                    TrilhaEtapas(
                      etapas: [
                        EtapaTrilha(titulo: 'Rascunho', situacao: st(0)),
                        EtapaTrilha(titulo: 'Coordenação', situacao: st(1)),
                        EtapaTrilha(titulo: 'No Diário', situacao: st(2)),
                      ],
                    ),
                    if (escopo.podeAprovarPlanoAula && p.status == StatusPlanoAula.aguardandoAprovacao) ...[
                      const SizedBox(height: Espaco.m),
                      Wrap(
                        spacing: Espaco.p,
                        alignment: WrapAlignment.end,
                        children: [
                          OutlinedButton(
                            onPressed: () => _devolver(context, p),
                            child: const Text('Devolver com comentário'),
                          ),
                          FilledButton.icon(
                            onPressed: () => ref.read(planosAulaProvider.notifier).aprovar(p.id),
                            icon: const Icon(Icons.check_rounded, size: 17),
                            label: const Text('Aprovar plano'),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Future<void> _devolver(BuildContext context, PlanoAula p) async {
    final ctrl = TextEditingController(text: 'Incluir recurso visual para o aluno acompanhado pelo AEE.');
    await mostrarModal<void>(
      context,
      titulo: 'Devolver plano para ajustes',
      subtitulo: '${p.componente} · ${p.turmaNome}',
      conteudo: (_) => TextField(controller: ctrl, maxLines: 3, decoration: const InputDecoration(labelText: 'Orientação da coordenação')),
      acoes: (ctx) => [
        TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancelar')),
        FilledButton(
          onPressed: () {
            ref.read(planosAulaProvider.notifier).devolver(p.id, ctrl.text.trim());
            Navigator.pop(ctx);
          },
          child: const Text('Enviar ajuste'),
        ),
      ],
    );
    ctrl.dispose();
  }

  Future<void> _novoPlano(BuildContext context) async {
    var comp = 'Matemática';
    var buscaBncc = '';
    var bnccSel = 'EF03MA05';
    final contCtrl = TextEditingController();
    final objCtrl = TextEditingController();
    final adapCtrl = TextEditingController();

    await mostrarCadastroEmPassos(
      context,
      titulo: 'Novo Plano de Aula',
      subtitulo: 'Sugestão de habilidades BNCC e adaptações PEI',
      preenchimentoRapido: () {
        comp = 'Matemática';
        bnccSel = 'EF03MA05';
        objCtrl.text = 'Resolver problemas simples usando contagem concreta e cálculo mental.';
        contCtrl.text = 'Adição com material dourado e jogos em dupla';
        adapCtrl.text = 'Cartões ilustrados, tempo estendido e uso de ábaco tátil.';
      },
      passos: [
        PassoCadastro(
          titulo: 'BNCC e Conteúdo',
          construir: (ctx) => StatefulBuilder(
            builder: (ctx, setS) {
              final opcoes = [
                for (final item in catalogoBnccPlanejamento)
                  if (buscaBncc.isEmpty ||
                      item.$1.toLowerCase().contains(buscaBncc.toLowerCase()) ||
                      item.$3.toLowerCase().contains(buscaBncc.toLowerCase()))
                    item,
              ];
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  DropdownButtonFormField<String>(
                    initialValue: comp,
                    decoration: const InputDecoration(labelText: 'Componente curricular'),
                    items: const [
                      DropdownMenuItem(value: 'Matemática', child: Text('Matemática')),
                      DropdownMenuItem(value: 'Língua Portuguesa', child: Text('Língua Portuguesa')),
                      DropdownMenuItem(value: 'Ciências', child: Text('Ciências')),
                    ],
                    onChanged: (v) => setS(() => comp = v ?? comp),
                  ),
                  const SizedBox(height: Espaco.m),
                  TextField(
                    onChanged: (v) => setS(() => buscaBncc = v),
                    decoration: const InputDecoration(
                      labelText: 'Buscar habilidade BNCC',
                      prefixIcon: Icon(Icons.search_rounded),
                    ),
                  ),
                  const SizedBox(height: Espaco.p),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      for (final item in opcoes)
                        ChoiceChip(
                          selected: bnccSel == item.$1,
                          label: Text('${item.$1} · ${item.$2}'),
                          onSelected: (_) => setS(() => bnccSel = item.$1),
                        ),
                    ],
                  ),
                  const SizedBox(height: Espaco.m),
                  TextField(controller: contCtrl, decoration: const InputDecoration(labelText: 'Conteúdo da semana')),
                  const SizedBox(height: Espaco.m),
                  TextField(controller: objCtrl, decoration: const InputDecoration(labelText: 'Objetivos pedagógicos')),
                ],
              );
            },
          ),
        ),
        PassoCadastro(
          titulo: 'Adaptação PEI',
          construir: (_) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Aviso(
                titulo: 'Turma possui aluno acompanhado pelo AEE',
                texto: 'Informe as adaptações para acessibilidade curricular.',
                cor: Cores.inclusao,
              ),
              const SizedBox(height: Espaco.m),
              TextField(controller: adapCtrl, maxLines: 3, decoration: const InputDecoration(labelText: 'Adaptações para PEI')),
            ],
          ),
        ),
      ],
      aoConcluir: () async {
        final escopo = ref.read(escopoProvider);
        final u = ref.read(usuarioProvider);
        ref.read(planosAulaProvider.notifier).adicionar(
              PlanoAula(
                id: 'pa-${DateTime.now().microsecondsSinceEpoch}',
                escolaNome: escopo.redeVisivel.escolas.first.nome,
                turmaNome: escopo.redeVisivel.turmas.first.nome,
                componente: comp,
                semana: 'Semana atual',
                professorNome: u?.nome ?? 'Prof.ª Adriana Silva',
                objetivos: objCtrl.text.trim().isEmpty ? 'Objetivo semanal alinhado à BNCC' : objCtrl.text.trim(),
                bncc: [bnccSel],
                conteudo: contCtrl.text.trim().isEmpty ? 'Conteúdo pedagógico planejado' : contCtrl.text.trim(),
                metodologia: 'Mediação em grupo com apoio visual',
                avaliacao: 'Participação e registro prático',
                adaptacaoPei: adapCtrl.text.trim().isEmpty ? 'Apoio visual e tempo estendido' : adapCtrl.text.trim(),
                status: StatusPlanoAula.aguardandoAprovacao,
              ),
            );
      },
    );
    contCtrl.dispose();
    objCtrl.dispose();
    adapCtrl.dispose();
  }
}
