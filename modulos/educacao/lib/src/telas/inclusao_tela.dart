import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nucleo_ui/nucleo_ui.dart';

import '../dados/providers.dart';
import '../dominio/modelos.dart';
import '../widgets/comum.dart';

/// Educação inclusiva: alunos acompanhados, PEI da escola e PTI da saúde.
class InclusaoTela extends ConsumerStatefulWidget {
  const InclusaoTela({super.key});

  static const passos = [
    PassoAjuda(
      titulo: 'Educação inclusiva',
      texto: 'Os alunos com TEA, TDAH e deficiências da rede. Aqui a saúde e a escola se encontram: '
          'o plano da clínica ou da UBS (PTI) vira metas na escola (PEI).',
    ),
    PassoAjuda(alvo: 'resumo', titulo: 'Resumo', texto: 'Quantos têm PEI, quantos já têm o PTI da saúde e quantos têm profissional de apoio.'),
    PassoAjuda(alvo: 'filtros', titulo: 'Pendências e filtros', texto: 'Use "Sem PEI" para ver quem ainda precisa do plano da escola. Em "Filtros" escolha condições e escolas.'),
    PassoAjuda(
      alvo: 'lista',
      titulo: 'Evolução e pendências',
      texto: 'A barra mostra quanto das metas do PEI o aluno já alcançou. A etiqueta "Sem PEI" pulsa em quem ainda '
          'precisa do plano da escola.',
    ),
  ];

  @override
  ConsumerState<InclusaoTela> createState() => _InclusaoTelaState();
}

class _InclusaoTelaState extends ConsumerState<InclusaoTela> {
  int _rapido = 0;
  String _busca = '';
  Map<String, Set<String>> _multi = {};

  @override
  Widget build(BuildContext context) {
    final rede = ref.watch(redeProvider);
    final t = Theme.of(context).textTheme;
    final todos = rede.inclusao;
    String curto(String n) => n.replaceFirst(RegExp(r'^(EMEB|Creche) '), '');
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
    ]..sort((a, b) => a.inclusao!.evolucaoPei.compareTo(b.inclusao!.evolucaoPei));
    final comPei = todos.where((a) => a.inclusao!.temPei).length;
    final apoio = todos.where((a) => a.inclusao!.profissionalApoio).length;
    return TelaPadrao(
      titulo: 'Educação inclusiva',
      subtitulo: '${todos.length} alunos acompanhados na rede',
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
        AlvoAjuda(
          id: 'filtros',
          child: BarraFiltros(
            dica: 'Buscar aluno',
            aoBuscar: (v) => setState(() => _busca = v),
            rapidos: const [FiltroRapido('Todos'), FiltroRapido('Sem PEI'), FiltroRapido('Com PTI da saúde'), FiltroRapido('Com profissional de apoio')],
            rapidoAtual: _rapido,
            aoMudarRapido: (i) => setState(() => _rapido = i),
            grupos: [
              GrupoFiltro('Condição', [for (final c in rede.inclusaoPorCondicao.keys) c.rotulo]),
              GrupoFiltro('Escola', [for (final e in rede.escolas) curto(e.nome)]),
            ],
            selecionados: _multi,
            aoMudarSelecionados: (m) => setState(() => _multi = m),
          ),
        ),
        AlvoAjuda(
          id: 'lista',
          child: ListaCartoes<Aluno>(
            itens: lista,
            vazio: const EstadoVazio(titulo: 'Ninguém aqui', texto: 'Nenhum aluno com esse filtro.'),
            cartao: (a) {
              final i = a.inclusao!;
              return CartaoItem(
                inicio: Iniciais(a.nome, cor: Cores.inclusao),
                titulo: a.nome,
                subtitulo: '${rede.turma(a.turmaId).nome} · ${rede.escola(a.escolaId).nome.replaceFirst(RegExp(r'^(EMEB|Creche) '), '')}',
                alerta: i.temPei ? null : (texto: 'Sem PEI', cor: Cores.alerta),
                explicacaoAlerta: 'Todo aluno com laudo precisa do Plano Educacional Individualizado feito pela escola.',
                etiquetas: [
                  Etiqueta(i.condicao.rotulo, cor: Cores.inclusao),
                  if (i.ptiSaude != null) Etiqueta('PTI: ${i.ptiSaude}', cor: Cores.sucesso, icone: Icons.health_and_safety_outlined)
                  else const Etiqueta('PTI não recebido', cor: Cores.textoSuave),
                  if (i.profissionalApoio) const Etiqueta('Profissional de apoio', cor: Cores.info),
                  if (i.aee) const Etiqueta('AEE', cor: Cores.info),
                ],
                direita: i.temPei
                    ? SizedBox(
                        width: 140,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text('PEI ${Formato.porcento(i.evolucaoPei, casas: 0)}', style: t.bodySmall?.copyWith(fontWeight: FontWeight.w700)),
                            const SizedBox(height: 6),
                            BarraProgresso(valor: i.evolucaoPei, cor: Cores.inclusao),
                          ],
                        ),
                      )
                    : null,
              );
            },
          ),
        ),
      ],
    );
  }
}
