import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:nucleo/nucleo.dart';
import 'package:nucleo_ui/nucleo_ui.dart';

import '../dados/escopo.dart';
import '../dados/providers.dart';
import '../dominio/modelos.dart';
import '../widgets/comum.dart';

/// Painel da Secretaria de Educação: visão moderna estilo Pinterest com 3D,
/// atalhos rápidos, leitura por IA, funil de matrícula e medidor semicircular.
class PainelEducacaoTela extends ConsumerWidget {
  const PainelEducacaoTela({super.key});

  static const passos = [
    PassoAjuda(
      titulo: 'Painel da rede',
      texto: 'Aqui você vê a rede municipal inteira de uma vez: alunos, frequência, notas, '
          'inclusão e o funil da creche. Os números se atualizam sozinhos com o que as escolas lançam.',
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
      texto: 'Os alertas e a leitura por IA mostram o que a Secretaria precisa resolver primeiro, '
          'como alunos do Bolsa Família com frequência baixa e crianças da inclusão sem PEI.',
    ),
    PassoAjuda(
      alvo: 'frequencia',
      titulo: 'Frequência por escola',
      texto: 'Cada barra é uma escola e o medidor semicircular resume a rede. O traço escuro marca 75%, '
          'o mínimo do Bolsa Família no ensino fundamental.',
    ),
    PassoAjuda(
      alvo: 'inclusao',
      titulo: 'Educação inclusiva e funil',
      texto: 'Acompanhe os alunos da inclusão ligados ao PTI da saúde e o funil da creche em tempo real.',
    ),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final rede = ref.watch(escopoProvider).redeVisivel;
    final fila = ref.watch(filaVagasProvider);
    final usuario = ref.watch(usuarioProvider);
    final hoje = ref.watch(hojeProvider);
    final aguardando = fila.where((p) => p.situacao == SituacaoPedido.aguardando).length;
    final encaixados = fila.where((p) => p.situacao == SituacaoPedido.encaixado).length;
    final matriculadosFila = fila.where((p) => p.situacao == SituacaoPedido.matriculado).length;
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
        CartaoDestaque3D(
          seloVivo: 'Rede online · Tempo real',
          titulo: 'Visão Territorial & Inteligência Educacional',
          subtitulo: 'Explore escolas no mapa com controles flutuantes ou acompanhe risco de evasão e VAAR em tempo real.',
          metrica: '${Formato.inteiro(rede.totalAlunos)} estudantes ativos',
          variacao: '↑ ${rede.escolas.length} unidades',
          emblema: const Emblema3D(assetNome: 'painel_rede.png', iconeFallback: Icons.map_rounded, tamanho: 68),
          acao: FilledButton.icon(
            onPressed: () => context.go('/educacao/mapa'),
            icon: const Icon(Icons.open_in_full_rounded, size: 17),
            label: const Text('Abrir Mapa Vivo'),
          ),
        ),
        AlvoAjuda(
          id: 'indicadores',
          child: Grade(
            filhos: [
              CartaoIndicador(
                rotulo: 'Alunos matriculados',
                valor: Formato.inteiro(rede.totalAlunos),
                variacao: '↑ 3,2%',
                detalhe: '${rede.escolas.length} unidades',
                icone: Icons.groups_2_outlined,
                onTap: () => context.go('/educacao/alunos'),
              ),
              CartaoIndicador(
                rotulo: 'Frequência da rede',
                valor: Formato.porcento(rede.frequenciaRede),
                variacao: 'Meta 90%',
                variacaoPositiva: rede.frequenciaRede >= .9,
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
        FaixaAtalhosRapidos(
          itens: [
            ItemAtalhoRapido(titulo: 'Transporte', subtitulo: 'Rotas no mapa HUD', icone: Icons.directions_bus_rounded, cor: Cores.primaria, onTap: () => context.go('/educacao/transporte')),
            ItemAtalhoRapido(titulo: 'Merenda PNAE', subtitulo: 'Cardápios e despensa', icone: Icons.restaurant_menu_rounded, cor: Cores.sucesso, onTap: () => context.go('/educacao/alimentacao')),
            ItemAtalhoRapido(titulo: 'Inclusão PEI', subtitulo: 'Mapa 5 áreas + PTI', icone: Icons.diversity_3_rounded, cor: Cores.inclusao, onTap: () => context.go('/educacao/inclusao')),
            ItemAtalhoRapido(titulo: 'Almoxarifado', subtitulo: 'NF-e OCR e QR/NFC', icone: Icons.inventory_2_rounded, cor: Cores.alerta, onTap: () => context.go('/educacao/almoxarifado')),
            ItemAtalhoRapido(titulo: 'VAAR & Censo', subtitulo: 'Repasse federal', icone: Icons.account_balance_rounded, cor: Cores.info, onTap: () => context.go('/educacao/vaar-educacenso')),
            ItemAtalhoRapido(titulo: 'Relatórios', subtitulo: 'Pastas com leitura IA', icone: Icons.summarize_rounded, cor: Cores.primaria, onTap: () => context.go('/educacao/relatorios')),
          ],
        ),
        AlvoAjuda(
          id: 'alertas',
          child: Column(
            children: [
              BlocoLeituraIA(
                resumo: 'Rede com ${Formato.porcento(rede.frequenciaRede)} de frequência e ${rede.bolsaFamiliaEmRisco.length} estudantes do Bolsa Família pedindo busca ativa. '
                    'Há ${Formato.plural(rede.semPei.length, 'aluno')} da inclusão aguardando elaboração do PEI.',
                nivel: rede.bolsaFamiliaEmRisco.isNotEmpty ? NivelLeituraIA.medio : NivelLeituraIA.baixo,
                pontosChave: [
                  'Fila creche: $aguardando aguardando · ${Formato.plural(encaixados, 'vaga encontrada', 'vagas encontradas')}',
                  'Educação Inclusiva: ${rede.comPtiDaSaude.length} de ${rede.inclusao.length} com PTI da saúde',
                ],
              ),
              if (rede.bolsaFamiliaEmRisco.isNotEmpty) ...[
                const SizedBox(height: Espaco.m),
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
              ],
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
                child: Column(
                  children: [
                    Center(
                      child: MedidorSemicirculo3D(
                        valor: rede.frequenciaRede,
                        rotulo: 'Frequência consolidada da rede',
                        cor: corFrequencia(rede.frequenciaRede),
                      ),
                    ),
                    const SizedBox(height: Espaco.m),
                    BarrasHorizontais(
                      linhaMeta: .75,
                      itens: [
                        for (final e in porFrequencia)
                          ItemGrafico(
                            e.nome.replaceFirst(RegExp(r'^(EMEF|EMEIF|EMEB|EMEI|Creche) (Municipal )?'), ''),
                            rede.frequenciaDa(e.id),
                            texto: Formato.porcento(rede.frequenciaDa(e.id)),
                            cor: corFrequencia(rede.frequenciaDa(e.id)),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            );
            final inclusaoEfunil = AlvoAjuda(
              id: 'inclusao',
              child: Column(
                children: [
                  FunilConversao3D(
                    titulo: 'Funil da matrícula (Creche & Pré)',
                    subtitulo: 'Da solicitação no app à vaga confirmada',
                    acao: TextButton(onPressed: () => context.go('/educacao/vagas'), child: const Text('Abrir fila')),
                    etapas: [
                      EtapaFunil(rotulo: 'Pedidos recebidos', valor: fila.length, cor: Cores.primaria, detalhe: '${fila.length} solicitações'),
                      EtapaFunil(rotulo: 'Vaga encontrada / alocada', valor: encaixados + matriculadosFila, cor: Cores.info, detalhe: '${encaixados + matriculadosFila} encaixados'),
                      EtapaFunil(rotulo: 'Matriculados confirmados', valor: matriculadosFila, cor: Cores.sucesso, detalhe: '$matriculadosFila confirmados'),
                    ],
                  ),
                  const SizedBox(height: Espaco.g),
                  _CartaoInclusao(),
                ],
              ),
            );
            if (c.maxWidth < 980) return Column(children: [frequencia, const SizedBox(height: Espaco.g), inclusaoEfunil]);
            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(flex: 3, child: frequencia),
                const SizedBox(width: Espaco.g),
                Expanded(flex: 2, child: inclusaoEfunil),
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
    final rede = ref.watch(escopoProvider).redeVisivel;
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
