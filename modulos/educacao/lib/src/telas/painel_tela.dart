import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:nucleo/nucleo.dart';
import 'package:nucleo_ui/nucleo_ui.dart';

import '../dados/providers.dart';
import '../dominio/modelos.dart';
import '../widgets/comum.dart';

/// Painel da Secretaria de Educação: a rede inteira numa tela.
class PainelEducacaoTela extends ConsumerWidget {
  const PainelEducacaoTela({super.key});

  static const passos = [
    PassoAjuda(
      titulo: 'Painel da rede',
      texto: 'Aqui você vê a rede municipal inteira de uma vez: alunos, frequência, notas, '
          'inclusão e a fila da creche. Os números se atualizam sozinhos com o que as escolas lançam.',
    ),
    PassoAjuda(
      alvo: 'indicadores',
      titulo: 'Os números principais',
      texto: 'Toque num cartão para abrir a lista completa. Ex.: em "Abaixo da frequência" '
          'você vê quem precisa de busca ativa.',
    ),
    PassoAjuda(
      alvo: 'alertas',
      titulo: 'O que precisa de atenção',
      texto: 'Os alertas mostram o que a Secretaria precisa resolver primeiro, como alunos do '
          'Bolsa Família com frequência baixa e crianças da inclusão sem PEI.',
    ),
    PassoAjuda(
      alvo: 'frequencia',
      titulo: 'Frequência por escola',
      texto: 'Cada barra é uma escola. O traço escuro marca 75%, o mínimo do Bolsa Família no '
          'ensino fundamental. Escolas em laranja ou vermelho pedem acompanhamento.',
    ),
    PassoAjuda(
      alvo: 'inclusao',
      titulo: 'Educação inclusiva',
      texto: 'Quantos alunos têm acompanhamento, de quais condições, e quantos já têm o plano '
          'da saúde (PTI) ligado ao plano da escola (PEI).',
    ),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final rede = ref.watch(redeProvider);
    final fila = ref.watch(filaVagasProvider);
    final usuario = ref.watch(usuarioProvider);
    final hoje = ref.watch(hojeProvider);
    final aguardando = fila.where((p) => p.situacao == SituacaoPedido.aguardando).length;
    final mediaRede = rede.mediaNotasRede;
    final porFrequencia = [...rede.escolas]..sort((a, b) => rede.frequenciaDa(a.id).compareTo(rede.frequenciaDa(b.id)));

    return TelaPadrao(
      titulo: '${Formato.saudacao(hoje)}${usuario == null ? '' : ', ${usuario.primeiroNome}'}',
      subtitulo: 'Rede municipal de ensino · ${rede.escolas.length} unidades · atualizado ${Formato.data(hoje)}',
      passos: passos,
      acoes: [
        OutlinedButton.icon(
          onPressed: () => context.go('/educacao/mapa'),
          icon: const Icon(Icons.map_outlined, size: 18),
          label: const Text('Mapa da rede'),
        ),
      ],
      filhos: [
        AlvoAjuda(
          id: 'indicadores',
          child: Grade(
            filhos: [
              CartaoIndicador(
                rotulo: 'Alunos matriculados',
                valor: Formato.inteiro(rede.totalAlunos),
                detalhe: '${rede.escolas.length} unidades',
                icone: Icons.groups_2_outlined,
                onTap: () => context.go('/educacao/alunos'),
              ),
              CartaoIndicador(
                rotulo: 'Frequência da rede',
                valor: Formato.porcento(rede.frequenciaRede),
                detalhe: '${rede.infrequentes.length} abaixo do mínimo',
                icone: Icons.fact_check_outlined,
                cor: corFrequencia(rede.frequenciaRede),
                onTap: () => context.go('/educacao/alunos?filtro=infrequentes'),
              ),
              CartaoIndicador(
                rotulo: 'Média de notas (fundamental)',
                valor: mediaRede == null ? '—' : Formato.decimal(mediaRede),
                detalhe: 'mínimo 6,0',
                icone: Icons.auto_graph_rounded,
                cor: mediaRede == null ? Cores.primaria : corMedia(mediaRede),
              ),
              CartaoIndicador(
                rotulo: 'Fila da creche',
                valor: Formato.inteiro(aguardando),
                detalhe: 'aguardando vaga',
                icone: Icons.child_friendly_outlined,
                cor: aguardando > 0 ? Cores.alerta : Cores.sucesso,
                onTap: () => context.go('/educacao/vagas'),
              ),
            ],
          ),
        ),
        AlvoAjuda(
          id: 'alertas',
          child: Column(
            children: [
              if (rede.bolsaFamiliaEmRisco.isNotEmpty)
                Aviso(
                  titulo: '${rede.bolsaFamiliaEmRisco.length} alunos do Bolsa Família abaixo da frequência mínima',
                  texto: 'O benefício da família pode ser suspenso. Encaminhe a busca ativa para as escolas.',
                  cor: Cores.perigo,
                  icone: Icons.warning_amber_rounded,
                  acao: TextButton(
                    onPressed: () => context.go('/educacao/alunos?filtro=bolsa'),
                    child: const Text('Ver alunos'),
                  ),
                ),
              if (rede.semPei.isNotEmpty) ...[
                const SizedBox(height: Espaco.m),
                Aviso(
                  titulo: '${rede.semPei.length} alunos da inclusão ainda sem PEI',
                  texto: 'Todo aluno com laudo precisa do Plano Educacional Individualizado.',
                  cor: Cores.inclusao,
                  icone: Icons.diversity_3_outlined,
                  acao: TextButton(
                    onPressed: () => context.go('/educacao/inclusao'),
                    child: const Text('Ver inclusão'),
                  ),
                ),
              ],
            ],
          ),
        ),
        LayoutBuilder(
          builder: (context, c) {
            final frequencia = AlvoAjuda(
              id: 'frequencia',
              child: Secao(
                titulo: 'Frequência por escola',
                subtitulo: 'Do menor para o maior · traço = 75%',
                acao: TextButton(onPressed: () => context.go('/educacao/escolas'), child: const Text('Ver escolas')),
                child: BarrasHorizontais(
                  linhaMeta: .75,
                  itens: [
                    for (final e in porFrequencia)
                      ItemGrafico(
                        e.nome.replaceFirst(RegExp(r'^(EMEB|Creche) '), ''),
                        rede.frequenciaDa(e.id),
                        texto: Formato.porcento(rede.frequenciaDa(e.id)),
                        cor: corFrequencia(rede.frequenciaDa(e.id)),
                      ),
                  ],
                ),
              ),
            );
            final inclusao = AlvoAjuda(id: 'inclusao', child: _CartaoInclusao());
            if (c.maxWidth < 980) return Column(children: [frequencia, const SizedBox(height: Espaco.g), inclusao]);
            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(flex: 3, child: frequencia),
                const SizedBox(width: Espaco.g),
                Expanded(flex: 2, child: inclusao),
              ],
            );
          },
        ),
      ],
    );
  }
}

class _CartaoInclusao extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final rede = ref.watch(redeProvider);
    final t = Theme.of(context).textTheme;
    final porCondicao = rede.inclusaoPorCondicao.entries.toList()..sort((a, b) => b.value.compareTo(a.value));
    const cores = [Cores.inclusao, Cores.info, Cores.sucesso, Cores.alerta, Cores.perigo, Cores.textoSuave];
    final total = rede.inclusao.length;
    final comPti = rede.comPtiDaSaude.length;
    return Secao(
      titulo: 'Educação inclusiva',
      subtitulo: '$total alunos acompanhados',
      acao: TextButton(onPressed: () => context.go('/educacao/inclusao'), child: const Text('Abrir')),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Rosca(
            centro: '$total',
            tamanho: 130,
            fatias: [
              for (final (i, e) in porCondicao.indexed) Fatia(e.key.rotulo, e.value.toDouble(), cores[i % cores.length]),
            ],
          ),
          const SizedBox(height: Espaco.g),
          Text('Plano da saúde ligado à escola', style: t.bodySmall),
          const SizedBox(height: Espaco.xs),
          Row(
            children: [
              Expanded(child: BarraProgresso(valor: total == 0 ? 0 : comPti / total, cor: Cores.inclusao)),
              const SizedBox(width: Espaco.m),
              Text('$comPti de $total', style: t.bodyMedium?.copyWith(fontWeight: FontWeight.w700)),
            ],
          ),
        ],
      ),
    );
  }
}
