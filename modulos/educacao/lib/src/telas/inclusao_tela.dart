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
    PassoAjuda(alvo: 'filtros', titulo: 'Pendências', texto: 'Use "Sem PEI" para ver quem ainda precisa do plano da escola.'),
    PassoAjuda(alvo: 'lista', titulo: 'Evolução de cada aluno', texto: 'A barra mostra quanto das metas do PEI o aluno já alcançou.'),
  ];

  @override
  ConsumerState<InclusaoTela> createState() => _InclusaoTelaState();
}

class _InclusaoTelaState extends ConsumerState<InclusaoTela> {
  bool _soSemPei = false;
  Condicao? _condicao;

  @override
  Widget build(BuildContext context) {
    final rede = ref.watch(redeProvider);
    final t = Theme.of(context).textTheme;
    final todos = rede.inclusao;
    final lista = [
      for (final a in todos)
        if ((!_soSemPei || !a.inclusao!.temPei) && (_condicao == null || a.inclusao!.condicao == _condicao)) a,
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
          child: Wrap(
            spacing: Espaco.p,
            runSpacing: Espaco.p,
            children: [
              FilterChip(label: const Text('Sem PEI'), selected: _soSemPei, onSelected: (v) => setState(() => _soSemPei = v)),
              ChoiceChip(label: const Text('Todas as condições'), selected: _condicao == null, onSelected: (_) => setState(() => _condicao = null)),
              for (final c in rede.inclusaoPorCondicao.keys)
                ChoiceChip(label: Text(c.rotulo), selected: _condicao == c, onSelected: (_) => setState(() => _condicao = c)),
            ],
          ),
        ),
        AlvoAjuda(
          id: 'lista',
          child: Superficie(
            child: TabelaDados<Aluno>(
              linhas: lista,
              vazio: const EstadoVazio(titulo: 'Ninguém aqui', texto: 'Nenhum aluno com esse filtro.'),
              colunas: [
                ColunaTabela('Aluno', flex: 3, (a) => NomeComAvatar(a.nome, sub: '${rede.turma(a.turmaId).nome} · ${rede.escola(a.escolaId).nome.replaceFirst(RegExp(r'^(EMEB|Creche) '), '')}')),
                ColunaTabela('Condição', (a) => Etiqueta(a.inclusao!.condicao.rotulo, cor: Cores.inclusao)),
                ColunaTabela('Plano da saúde', flex: 2, (a) => Text(a.inclusao!.ptiSaude ?? 'Não recebido', style: a.inclusao!.ptiSaude == null ? t.bodySmall : t.bodyMedium)),
                ColunaTabela('Evolução do PEI', flex: 2, (a) {
                  final i = a.inclusao!;
                  if (!i.temPei) return const Etiqueta('Sem PEI', cor: Cores.alerta);
                  return Row(
                    children: [
                      Expanded(child: BarraProgresso(valor: i.evolucaoPei, cor: Cores.inclusao)),
                      const SizedBox(width: Espaco.p),
                      Text(Formato.porcento(i.evolucaoPei, casas: 0), style: t.bodySmall),
                    ],
                  );
                }),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
