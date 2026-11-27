import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nucleo_ui/nucleo_ui.dart';

import '../dados/pei_demo.dart';
import '../dados/providers.dart';
import '../dominio/modelos.dart';
import '../widgets/comum.dart';
import '../widgets/mapa_sensorial_pei.dart';

/// 019 · Educação inclusiva, PEI e Currículo Adaptado integrado ao PTI da saúde.
class InclusaoTela extends ConsumerStatefulWidget {
  const InclusaoTela({super.key});

  static const passos = [
    PassoAjuda(
      titulo: 'Educação inclusiva, PEI e Currículo Adaptado',
      texto: 'Os alunos com TEA, TDAH e deficiências da rede. Aqui a saúde e a escola se encontram: '
          'o plano da clínica ou da UBS (PTI) vira metas na escola (PEI).',
    ),
    PassoAjuda(alvo: 'resumo', titulo: 'Resumo', texto: 'Quantos têm PEI, quantos já têm o PTI da saúde e quantos têm profissional de apoio.'),
    PassoAjuda(alvo: 'filtros', titulo: 'Pendências e filtros', texto: 'Use "Sem PEI" para ver quem ainda precisa do plano da escola. Em "Filtros" escolha condições e escolas.'),
    PassoAjuda(
      alvo: 'lista',
      titulo: 'Evolução e mapa do aluno',
      texto: 'Toque num aluno à esquerda para abrir ao lado o mapa das áreas do PEI, metas ligadas ao PTI e currículo adaptado. '
          'A etiqueta "Sem PEI" pulsa em quem precisa de elaboração urgente.',
    ),
  ];

  @override
  ConsumerState<InclusaoTela> createState() => _InclusaoTelaState();
}

class _InclusaoTelaState extends ConsumerState<InclusaoTela> {
  int _rapido = 0;
  String _busca = '';
  String _ordenacao = 'Menor evolução PEI';
  Map<String, Set<String>> _multi = {};
  String? _selecionadoId;

  @override
  Widget build(BuildContext context) {
    final rede = ref.watch(redeProvider);
    final dossies = ref.watch(peiProvider);
    final t = Theme.of(context).textTheme;
    final todos = rede.inclusao;
    String curto(String n) => n.replaceFirst(RegExp(r'^(EMEF|EMEIF|EMEB|EMEI|Creche) (Municipal )?'), '');
    final condicoes = _multi['Condição'] ?? const <String>{};
    final escolas = _multi['Escola'] ?? const <String>{};
    final b = _busca.toLowerCase();
    bool rapido(Aluno a) => switch (_rapido) {
          1 => !a.inclusao!.temPei,
          2 => a.inclusao!.ptiSaude != null,
          3 => a.inclusao!.profissionalApoio,
          _ => true,
        };
    final lista = [
      for (final a in todos)
        if (rapido(a) &&
            (condicoes.isEmpty || condicoes.contains(a.inclusao!.condicao.rotulo)) &&
            (escolas.isEmpty || escolas.contains(curto(rede.escola(a.escolaId).nome))) &&
            (b.isEmpty || a.nome.toLowerCase().contains(b)))
          a,
    ];

    if (_ordenacao == 'Nome (A-Z)') {
      lista.sort((a, b) => a.nome.compareTo(b.nome));
    } else {
      lista.sort((a, b) => a.inclusao!.evolucaoPei.compareTo(b.inclusao!.evolucaoPei));
    }

    final alunoAtivo = lista.isEmpty
        ? (todos.isEmpty ? null : todos.first)
        : lista.firstWhere((a) => a.id == _selecionadoId, orElse: () => lista.first);

    final comPei = todos.where((a) => a.inclusao!.temPei).length;
    final apoio = todos.where((a) => a.inclusao!.profissionalApoio).length;

    return TelaPadrao(
      titulo: 'Educação inclusiva',
      subtitulo: '${todos.length} alunos acompanhados · PEI, Currículo Adaptado e PTI Saúde',
      passos: InclusaoTela.passos,
      filhos: [
        AlvoAjuda(
          id: 'resumo',
          child: Grade(
            filhos: [
              CartaoIndicador(rotulo: 'Com PEI', valor: '$comPei', detalhe: 'de ${todos.length} alunos', icone: Icons.assignment_turned_in_outlined, cor: Cores.inclusao),
              CartaoIndicador(rotulo: 'PTI da saúde recebido', valor: '${rede.comPtiDaSaude.length}', detalhe: 'UBS, CAPS e clínicas', icone: Icons.health_and_safety_outlined, cor: Cores.sucesso),
              CartaoIndicador(rotulo: 'Sem PEI', valor: '${rede.semPei.length}', detalhe: 'precisam do plano', icone: Icons.pending_actions_outlined, cor: rede.semPei.isEmpty ? Cores.sucesso : Cores.alerta),
              CartaoIndicador(rotulo: 'Profissional de apoio', valor: '$apoio', detalhe: 'em sala de aula', icone: Icons.support_agent_outlined, cor: Cores.info),
            ],
          ),
        ),
        BlocoLeituraIA(
          resumo: 'Há ${rede.semPei.length} aluno(s) aguardando criação do PEI escolar e '
              '${rede.comPtiDaSaude.length} com PTI terapêutico compartilhado pela Secretaria de Saúde.',
          nivel: rede.semPei.isNotEmpty ? NivelLeituraIA.medio : NivelLeituraIA.baixo,
          pontosChave: const ['Integração ativa com UBS e CAPS', 'Alertas de alergias integrados à merenda'],
        ),
        AlvoAjuda(
          id: 'filtros',
          child: BarraFiltros(
            dica: 'Buscar aluno',
            aoBuscar: (v) => setState(() => _busca = v),
            rapidos: const [
              FiltroRapido('Todos'),
              FiltroRapido('Sem PEI'),
              FiltroRapido('Com PTI da saúde'),
              FiltroRapido('Com profissional de apoio'),
            ],
            rapidoAtual: _rapido,
            aoMudarRapido: (i) => setState(() => _rapido = i),
            grupos: [
              GrupoFiltro('Condição', [for (final c in rede.inclusaoPorCondicao.keys) c.rotulo]),
              GrupoFiltro('Escola', [for (final e in rede.escolas) curto(e.nome)]),
            ],
            selecionados: _multi,
            aoMudarSelecionados: (m) => setState(() => _multi = m),
            opcoesOrdenacao: const ['Menor evolução PEI', 'Nome (A-Z)'],
            ordenacaoAtual: _ordenacao,
            aoMudarOrdenacao: (o) => setState(() => _ordenacao = o),
            aoExportarExcel: () => _exportar(context, lista, 'Excel'),
            aoExportarPdf: () => _exportar(context, lista, 'PDF'),
          ),
        ),
        AlvoAjuda(
          id: 'lista',
          child: SplitDetalhe(
            flexLista: 5,
            flexDetalhe: 5,
            lista: ListaCartoes<Aluno>(
              itens: lista,
              vazio: const EstadoVazio(titulo: 'Ninguém aqui', texto: 'Nenhum aluno com esse filtro.'),
              cartao: (a) {
                final i = a.inclusao!;
                final progresso = dossies[a.id]?.progressoMedio ?? i.evolucaoPei;
                final selecionado = alunoAtivo?.id == a.id;
                return CartaoItem(
                  inicio: Iniciais(a.nome, cor: selecionado ? Cores.primaria : Cores.inclusao),
                  titulo: a.nome,
                  subtitulo: '${rede.turma(a.turmaId).nome} · ${curto(rede.escola(a.escolaId).nome)}',
                  alerta: i.temPei ? null : (texto: 'Sem PEI', cor: Cores.alerta),
                  explicacaoAlerta: 'Todo aluno com laudo precisa do Plano Educacional Individualizado feito pela escola.',
                  etiquetas: [
                    Etiqueta(i.condicao.rotulo, cor: Cores.inclusao),
                    if (i.ptiSaude != null) Etiqueta('PTI: ${i.ptiSaude}', cor: Cores.sucesso, icone: Icons.health_and_safety_outlined) else const Etiqueta('PTI não recebido', cor: Cores.textoSuave),
                    if (i.profissionalApoio) const Etiqueta('Profissional de apoio', cor: Cores.info),
                  ],
                  direita: i.temPei
                      ? SizedBox(
                          width: 110,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text('PEI ${Formato.porcento(progresso, casas: 0)}', style: t.bodySmall?.copyWith(fontWeight: FontWeight.w700)),
                              const SizedBox(height: 6),
                              BarraProgresso(valor: progresso, cor: Cores.inclusao),
                            ],
                          ),
                        )
                      : null,
                  onTap: () => setState(() => _selecionadoId = a.id),
                );
              },
            ),
            detalhe: alunoAtivo == null
                ? const SizedBox.shrink()
                : PainelDetalhePei(
                    aluno: alunoAtivo,
                    escolaNome: curto(rede.escola(alunoAtivo.escolaId).nome),
                    turmaNome: rede.turma(alunoAtivo.turmaId).nome,
                  ),
          ),
        ),
      ],
    );
  }

  void _exportar(BuildContext context, List<Aluno> lista, String formato) {
    mostrarPreviaExportacaoModal(
      context,
      titulo: 'Educação Inclusiva · PEI & PTI',
      subtitulo: '${lista.length} alunos · Formato: $formato',
      colunas: const ['Aluno', 'Condição', 'PEI', 'PTI Saúde', 'Apoio'],
      linhas: [
        for (final a in lista)
          [
            a.nome,
            a.inclusao!.condicao.rotulo,
            a.inclusao!.temPei ? Formato.porcento(a.inclusao!.evolucaoPei, casas: 0) : 'Pendente',
            a.inclusao!.ptiSaude ?? 'Não recebido',
            a.inclusao!.profissionalApoio ? 'Sim' : 'Não',
          ],
      ],
    );
  }
}
