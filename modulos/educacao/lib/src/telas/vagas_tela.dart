import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nucleo_ui/nucleo_ui.dart';

import '../dados/providers.dart';
import '../dominio/modelos.dart';
import '../widgets/comum.dart';

/// Vagas e matrícula: fila da creche e da pré-escola, com matrícula automática.
class VagasTela extends ConsumerWidget {
  const VagasTela({super.key});

  static const passos = [
    PassoAjuda(
      titulo: 'Vagas e matrícula',
      texto: 'A família pede a vaga pelo app ou na Secretaria e o pedido entra nesta fila. '
          'Sem fila no balcão e sem papel.',
    ),
    PassoAjuda(
      alvo: 'automatica',
      titulo: 'Matrícula automática',
      texto: 'Um toque e o sistema procura vaga para cada criança: primeiro quem tem prioridade '
          'legal, depois por ordem de pedido. Busca turma da idade da criança, primeiro no mesmo bairro.',
    ),
    PassoAjuda(
      alvo: 'fila',
      titulo: 'Confirmar a matrícula',
      texto: 'Os pedidos com "Vaga encontrada" mostram a escola sugerida. Confira e toque em '
          '"Matricular". A família recebe o aviso no app.',
    ),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final rede = ref.watch(redeProvider);
    final fila = ref.watch(filaVagasProvider);
    final t = Theme.of(context).textTheme;
    int conta(SituacaoPedido s) => fila.where((p) => p.situacao == s).length;
    final ordem = [...fila]
      ..sort((a, b) {
        final s = a.situacao.index.compareTo(b.situacao.index);
        if (s != 0) return -s;
        if ((a.prioridade != null) != (b.prioridade != null)) return a.prioridade != null ? -1 : 1;
        return a.pedidoEm.compareTo(b.pedidoEm);
      });
    return TelaPadrao(
      titulo: 'Vagas e matrícula',
      subtitulo: 'Creche e pré-escola · ${fila.length} pedidos',
      passos: passos,
      acoes: [
        AlvoAjuda(
          id: 'automatica',
          child: FilledButton.icon(
            onPressed: conta(SituacaoPedido.aguardando) == 0
                ? null
                : () {
                    final n = ref.read(filaVagasProvider.notifier).encaixar();
                    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                      content: Text(n == 0 ? 'Nenhuma vaga livre para os pedidos da fila.' : '$n crianças ganharam vaga. Confira e confirme a matrícula.'),
                    ));
                  },
            icon: const Icon(Icons.auto_fix_high_rounded, size: 18),
            label: const Text('Matrícula automática'),
          ),
        ),
      ],
      filhos: [
        Grade(
          filhos: [
            CartaoIndicador(rotulo: 'Aguardando vaga', valor: '${conta(SituacaoPedido.aguardando)}', icone: Icons.hourglass_top_rounded, cor: Cores.alerta),
            CartaoIndicador(rotulo: 'Vaga encontrada', valor: '${conta(SituacaoPedido.encaixado)}', icone: Icons.task_alt_rounded, cor: Cores.info),
            CartaoIndicador(rotulo: 'Matriculados', valor: '${conta(SituacaoPedido.matriculado)}', icone: Icons.how_to_reg_outlined, cor: Cores.sucesso),
            CartaoIndicador(
              rotulo: 'Com prioridade legal',
              valor: '${fila.where((p) => p.prioridade != null && p.situacao == SituacaoPedido.aguardando).length}',
              detalhe: 'aguardando',
              icone: Icons.priority_high_rounded,
              cor: Cores.perigo,
            ),
          ],
        ),
        AlvoAjuda(
          id: 'fila',
          child: Secao(
            titulo: 'Fila de pedidos',
            subtitulo: 'Prioridade legal primeiro, depois a data do pedido',
            child: TabelaDados<PedidoVaga>(
              linhas: ordem,
              colunas: [
                ColunaTabela('Criança', flex: 3, (p) => NomeComAvatar(p.crianca, sub: 'Resp.: ${p.responsavel} · ${p.bairro}')),
                ColunaTabela('Pedido em', (p) => Text(Formato.data(p.pedidoEm), style: t.bodySmall)),
                ColunaTabela('Prioridade', flex: 2, (p) => p.prioridade == null ? Text('—', style: t.bodySmall) : Etiqueta(p.prioridade!, cor: Cores.perigo)),
                ColunaTabela('Situação', flex: 3, alinharDireita: true, (p) => switch (p.situacao) {
                  SituacaoPedido.aguardando => const Etiqueta('Aguardando vaga', cor: Cores.alerta),
                  SituacaoPedido.matriculado => Etiqueta('Matriculado · ${_curto(rede.escola(p.escolaSugeridaId!).nome)}', cor: Cores.sucesso),
                  SituacaoPedido.encaixado => Wrap(
                    spacing: Espaco.p,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(_curto(rede.escola(p.escolaSugeridaId!).nome), style: t.bodySmall),
                      FilledButton.tonal(
                        onPressed: () => ref.read(filaVagasProvider.notifier).matricular(p.id),
                        child: const Text('Matricular'),
                      ),
                    ],
                  ),
                }),
              ],
            ),
          ),
        ),
      ],
    );
  }

  static String _curto(String nome) => nome.replaceFirst(RegExp(r'^(EMEB|Creche) '), '');
}
