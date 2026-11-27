import 'package:cadastros/cadastros.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nucleo/nucleo.dart';
import 'package:nucleo_ui/nucleo_ui.dart';

import '../dados/providers.dart';
import '../dominio/financas.dart';

/// Contas a pagar ou a receber: vencidas, de hoje, a vencer e pagas.
class ContasTela extends ConsumerStatefulWidget {
  const ContasTela({super.key, required this.tipo});
  final TipoConta tipo;

  static const passosPagar = [
    PassoAjuda(titulo: 'Contas a pagar', texto: 'Tudo o que a empresa deve, com vencimento. Os boletos das notas de Compras e a folha do RH entram sozinhos.'),
    PassoAjuda(alvo: 'filtros', titulo: 'O que vence', texto: 'Vencidas primeiro, depois as de hoje e as dos próximos 7 dias.'),
    PassoAjuda(alvo: 'lista', titulo: 'Baixar', texto: '"Pagar" registra o pagamento e tira do fluxo de caixa. A origem mostra de onde a conta veio.'),
  ];

  static const passosReceber = [
    PassoAjuda(titulo: 'Contas a receber', texto: 'Serviços particulares, cremações para parceiros e outras receitas. As mensalidades dos planos ficam na tela de mensalidades.'),
    PassoAjuda(alvo: 'filtros', titulo: 'Em atraso', texto: 'O filtro "Vencidas" mostra quem está devendo e há quantos dias.'),
    PassoAjuda(alvo: 'lista', titulo: 'Receber', texto: '"Receber" registra a entrada do dinheiro e atualiza o saldo.'),
  ];

  @override
  ConsumerState<ContasTela> createState() => _ContasTelaState();
}

class _ContasTelaState extends ConsumerState<ContasTela> {
  int _rapido = 0;
  String _busca = '';

  @override
  Widget build(BuildContext context) {
    final hoje = ref.watch(hojeProvider);
    final pagar = widget.tipo == TipoConta.pagar;
    final todas = ref.watch(contasProvider).where((c) => c.tipo == widget.tipo).toList()..sort((a, b) => a.vencimento.compareTo(b.vencimento));
    final q = RegrasCadastro.normalizar(_busca.trim());
    final limite7 = DateTime(hoje.year, hoje.month, hoje.day + 7);
    bool emAberto(Conta c) => c.situacao(hoje) != SituacaoConta.paga;
    final lista = [
      for (final c in todas)
        if ((q.isEmpty || RegrasCadastro.normalizar('${c.descricao} ${c.contraparte} ${c.documento ?? ''}').contains(q)) &&
            switch (_rapido) {
              0 => emAberto(c),
              1 => c.situacao(hoje) == SituacaoConta.vencida,
              2 => emAberto(c) && !c.vencimento.isAfter(limite7),
              _ => c.situacao(hoje) == SituacaoConta.paga,
            })
          c,
    ];
    double soma(bool Function(Conta) f) => todas.where(f).fold(0, (s, c) => s + c.valor);
    final vencidas = soma((c) => c.situacao(hoje) == SituacaoConta.vencida);
    final semana = soma((c) => emAberto(c) && !c.vencimento.isAfter(limite7) && c.situacao(hoje) != SituacaoConta.vencida);
    final aberto = soma(emAberto);
    final cor = pagar ? Cores.perigo : Cores.sucesso;

    return TelaPadrao(
      titulo: pagar ? 'Contas a pagar' : 'Contas a receber',
      subtitulo: pagar ? 'Fornecedores, folha, impostos e despesas fixas' : 'Serviços particulares, cremações e outras receitas',
      passos: pagar ? ContasTela.passosPagar : ContasTela.passosReceber,
      filhos: [
        Grade(
          maxColunas: 3,
          larguraMinima: 220,
          filhos: [
            CartaoIndicador(rotulo: 'Em aberto', valor: Formato.moedaCurta(aberto), icone: pagar ? Icons.outbox_outlined : Icons.move_to_inbox_outlined, detalhe: Formato.plural(todas.where(emAberto).length, 'conta')),
            CartaoIndicador(rotulo: 'Vencidas', valor: Formato.moedaCurta(vencidas), icone: Icons.warning_amber_rounded, cor: vencidas > 0 ? Cores.perigo : Cores.sucesso, detalhe: vencidas > 0 ? (pagar ? 'Juros e multa correndo' : 'Cobrar') : 'Nada vencido'),
            CartaoIndicador(rotulo: 'Hoje e próximos 7 dias', valor: Formato.moedaCurta(semana), icone: Icons.date_range_outlined, cor: cor),
          ],
        ),
        AlvoAjuda(
          id: 'filtros',
          child: BarraFiltros(
            dica: 'Buscar descrição, ${pagar ? 'fornecedor' : 'cliente'} ou nota',
            aoBuscar: (v) => setState(() => _busca = v),
            rapidos: const [FiltroRapido('Em aberto'), FiltroRapido('Vencidas'), FiltroRapido('Próximos 7 dias'), FiltroRapido('Pagas')],
            rapidoAtual: _rapido,
            aoMudarRapido: (v) => setState(() => _rapido = v),
          ),
        ),
        AlvoAjuda(
          id: 'lista',
          child: VisaoDados<Conta>(
            titulo: pagar ? 'A pagar' : 'A receber',
            itens: lista,
            chaveItem: (c) => c.codigo,
            rotuloContagem: 'contas',
            colunas: [
              ColunaGrade(chave: 'venc', titulo: 'Vencimento', texto: (c) => Formato.data(c.vencimento), ordenavel: (c) => c.vencimento.millisecondsSinceEpoch, largura: 110),
              ColunaGrade(chave: 'desc', titulo: 'Descrição', texto: (c) => c.descricao, largura: 280),
              ColunaGrade(chave: 'quem', titulo: pagar ? 'Fornecedor' : 'Cliente', texto: (c) => c.contraparte, largura: 220, agrupavel: true),
              ColunaGrade(chave: 'cat', titulo: 'Categoria', texto: (c) => c.categoria.rotulo, largura: 200, agrupavel: true),
              ColunaGrade(chave: 'valor', titulo: 'Valor', texto: (_) => '', numero: (c) => c.valor, formatarNumero: (v) => Formato.moeda(v), largura: 120),
              ColunaGrade(chave: 'sit', titulo: 'Situação', texto: (c) => c.situacao(hoje).rotulo, largura: 110, agrupavel: true),
              ColunaGrade(chave: 'origem', titulo: 'Origem', texto: (c) => c.origem, largura: 170, agrupavel: true),
            ],
            construtorCartoes: (context, itens) => ListaCartoes<Conta>(
              itens: itens,
              vazio: const EstadoVazio(titulo: 'Nenhuma conta', texto: 'Mude o filtro.', icone: Icons.verified_outlined),
              cartao: (c) {
                final s = c.situacao(hoje);
                return CartaoItem(
                  inicio: Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(color: cor.withValues(alpha: .1), borderRadius: BorderRadius.circular(Raio.m)),
                    child: Icon(c.categoria.icone, color: cor, size: 22),
                  ),
                  titulo: c.descricao,
                  subtitulo: '${c.contraparte} · ${c.categoria.rotulo} · vence ${Formato.data(c.vencimento)} · ${c.origem}',
                  alerta: s == SituacaoConta.vencida
                      ? (texto: 'Vencida há ${c.diasAtraso(hoje)} dias', cor: Cores.perigo)
                      : s == SituacaoConta.hoje
                      ? (texto: 'Vence hoje', cor: Cores.alerta)
                      : null,
                  explicacaoAlerta: pagar ? 'Pague para não correr juros e multa.' : 'Cobre o cliente.',
                  etiquetas: [if (s == SituacaoConta.paga) Etiqueta('${pagar ? 'Paga' : 'Recebida'} em ${Formato.data(c.pagaEm!)}', cor: Cores.sucesso)],
                  direita: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(Formato.moeda(c.valor), style: Theme.of(context).textTheme.titleMedium),
                      if (s != SituacaoConta.paga)
                        TextButton(
                          onPressed: () {
                            ref.read(baixasProvider.notifier).baixar(c.codigo);
                            ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('${c.descricao}: ${pagar ? 'pagamento' : 'recebimento'} registrado.')));
                          },
                          child: Text(pagar ? 'Pagar' : 'Receber'),
                        ),
                    ],
                  ),
                );
              },
            ),
          ),
        ),
      ],
    );
  }
}
