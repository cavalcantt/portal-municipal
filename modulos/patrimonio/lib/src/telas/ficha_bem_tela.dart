import 'package:cadastros/cadastros.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:nucleo/nucleo.dart';
import 'package:nucleo_ui/nucleo_ui.dart';

import '../dados/providers.dart';
import '../dominio/bem.dart';
import '../widgets/formularios_bem.dart';
import '../widgets/plaqueta.dart';

/// Ficha do bem: abre pelo QR da plaqueta (/patrimonio/bem?n=PAT-000001).
class FichaBemTela extends ConsumerWidget {
  const FichaBemTela({super.key});

  static const passos = [
    PassoAjuda(titulo: 'Ficha do bem', texto: 'Tudo sobre o bem: onde está, quem responde por ele, quanto custou e quanto vale hoje.'),
    PassoAjuda(alvo: 'acoes', titulo: 'O que dá para fazer', texto: 'Transferir de lugar, mandar para a manutenção (e registrar a volta com o custo) ou dar baixa com o motivo.'),
    PassoAjuda(alvo: 'historico', titulo: 'Histórico', texto: 'Cada mudança fica registrada com a data e quem fez. Nada se apaga.'),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final numero = RegrasPatrimonio.numeroDoTexto(GoRouterState.of(context).uri.queryParameters['n'] ?? '') ?? '';
    final bens = ref.watch(bensProvider);
    final grupo = ref.watch(empresasGrupoProvider);
    final cad = ref.watch(cadastrosProvider);
    final hoje = ref.watch(hojeProvider);
    final org = ref.watch(organizacaoProvider);
    final bem = bens.where((b) => b.numero == numero).firstOrNull;

    if (bem == null) {
      return TelaPadrao(
        titulo: 'Bem não encontrado',
        passos: passos,
        filhos: [
          EstadoVazio(titulo: numero.isEmpty ? 'Número inválido' : '$numero não existe', texto: 'Confira o número da plaqueta ou procure na lista de bens.'),
          Center(child: OutlinedButton(onPressed: () => context.go('/patrimonio/bens'), child: const Text('Ver todos os bens'))),
        ],
      );
    }

    final empresa = grupo.empresa(bem.lugar.empresa);
    final manutencoes = bem.historico.where((m) => m.custo != null).fold(0.0, (s, m) => s + m.custo!);
    Widget linha(String rotulo, String valor) => Padding(
      padding: const EdgeInsets.symmetric(vertical: Espaco.xs),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(width: 150, child: Text(rotulo, style: const TextStyle(color: Cores.textoSuave))),
          Expanded(child: Text(valor, style: const TextStyle(fontWeight: FontWeight.w600))),
        ],
      ),
    );

    return TelaPadrao(
      titulo: '${bem.numero} · ${bem.descricao}',
      subtitulo: '${bem.situacao.rotulo} · ${bem.categoria.rotulo}',
      passos: passos,
      filhos: [
        if (bem.situacao == SituacaoBem.semPlaqueta)
          DicaSistema(texto: 'Este bem ainda está sem plaqueta. Imprima, cole no bem e marque aqui.', acao: 'Plaqueta colada', aoAgir: () => ref.read(bensProvider.notifier).colarPlaqueta(bem.numero)),
        if (bem.naoEncontrado) const Aviso(titulo: 'Não encontrado no inventário', texto: 'Procure o bem e, ao achar, toque em "Conferir agora".', cor: Cores.perigo),
        ColunasResponsivas(
          filhos: [
            Secao(
              titulo: 'Dados do bem',
              child: Column(
                children: [
                  linha('Empresa', empresa == null ? bem.lugar.empresa : '${empresa.nome} · ${empresa.cnpj}'),
                  linha('Onde está', '${bem.lugar.filial} · ${bem.lugar.sala}'),
                  linha('Responsável', bem.lugar.responsavel),
                  if (bem.marca != null) linha('Marca e modelo', bem.marca!),
                  if (bem.serie != null) linha('Número de série', bem.serie!),
                  linha('Compra', '${Formato.moeda(bem.valor)} em ${Formato.data(bem.aquisicao)}'),
                  linha('Vale hoje', '${Formato.moeda(bem.valorAtual(hoje))} (vida útil de ${bem.categoria.vidaUtilAnos} anos)'),
                  if (manutencoes > 0) linha('Gasto com conserto', Formato.moeda(manutencoes)),
                  if (bem.notaFiscal != null) linha('Nota fiscal', bem.notaFiscal!),
                  if (bem.fornecedor != null) linha('Fornecedor', cad.fornecedor(bem.fornecedor!)?.nomeFantasia ?? bem.fornecedor!),
                  if (bem.pedido != null) linha('Pedido de compra', bem.pedido!),
                  linha('Última conferência', bem.conferidoEm == null ? 'Nunca conferido' : Formato.data(bem.conferidoEm!)),
                ],
              ),
            ),
            Secao(
              titulo: 'Plaqueta',
              subtitulo: 'O QR abre esta ficha no celular',
              child: Center(child: Plaqueta(bem: bem, organizacao: org.nome, largura: 300)),
            ),
          ],
        ),
        if (bem.ativo)
          AlvoAjuda(
            id: 'acoes',
            child: Wrap(
              spacing: Espaco.m,
              runSpacing: Espaco.m,
              children: [
                FilledButton.icon(onPressed: () => abrirTransferenciaBem(context, ref, bem), icon: const Icon(Icons.swap_horiz_rounded, size: 18), label: const Text('Transferir')),
                OutlinedButton.icon(
                  onPressed: () => abrirManutencaoBem(context, ref, bem),
                  icon: const Icon(Icons.build_outlined, size: 18),
                  label: Text(bem.situacao == SituacaoBem.emManutencao ? 'Voltou da manutenção' : 'Mandar para manutenção'),
                ),
                OutlinedButton.icon(
                  onPressed: () {
                    ref.read(bensProvider.notifier).conferir(bem.numero);
                    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('${bem.numero} conferido.')));
                  },
                  icon: const Icon(Icons.fact_check_outlined, size: 18),
                  label: const Text('Conferir agora'),
                ),
                TextButton.icon(
                  onPressed: () => abrirBaixaBem(context, ref, bem),
                  style: TextButton.styleFrom(foregroundColor: Cores.perigo),
                  icon: const Icon(Icons.remove_circle_outline_rounded, size: 18),
                  label: const Text('Dar baixa'),
                ),
              ],
            ),
          ),
        AlvoAjuda(
          id: 'historico',
          child: Secao(
            titulo: 'Histórico',
            child: LinhaDoTempo(
              agora: hoje,
              limite: 20,
              eventos: [
                for (final (i, m) in bem.historico.reversed.indexed)
                  EventoLinha(
                    chave: '${bem.numero}-$i-${m.quando.microsecondsSinceEpoch}',
                    icone: m.tipo.icone,
                    cor: switch (m.tipo) {
                      TipoMovimentoBem.baixa || TipoMovimentoBem.naoEncontrado => Cores.perigo,
                      TipoMovimentoBem.manutencao => Cores.alerta,
                      _ => Cores.primaria,
                    },
                    titulo: m.tipo.rotulo,
                    subtitulo: [?m.texto, m.quem].join(' · '),
                    quando: m.quando,
                    valor: m.custo == null ? null : Formato.moeda(m.custo!),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
