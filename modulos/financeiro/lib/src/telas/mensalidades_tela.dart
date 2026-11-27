import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nucleo/nucleo.dart';
import 'package:nucleo_ui/nucleo_ui.dart';

import '../dados/demo_financeiro.dart';
import '../dados/providers.dart';
import '../dominio/financas.dart';

/// Mensalidades dos planos: a carteira, a inadimplência por faixa e quem cobrar.
class MensalidadesTela extends ConsumerStatefulWidget {
  const MensalidadesTela({super.key});

  static const passos = [
    PassoAjuda(titulo: 'Mensalidades dos planos', texto: 'A receita que se repete todo mês: contratos ativos, quanto entra e quanto está atrasado.'),
    PassoAjuda(alvo: 'faixas', titulo: 'Inadimplência por faixa', texto: 'Quanto mais tempo de atraso, mais difícil receber. Priorize quem está entre 1 e 30 dias.'),
    PassoAjuda(alvo: 'lista', titulo: 'Cobrar', texto: '"Copiar mensagem" prepara o texto de cobrança para enviar à família pelo canal da empresa. Nada é enviado sozinho.'),
  ];

  @override
  ConsumerState<MensalidadesTela> createState() => _MensalidadesTelaState();
}

class _MensalidadesTelaState extends ConsumerState<MensalidadesTela> {
  int _faixa = 0;

  @override
  Widget build(BuildContext context) {
    final hoje = ref.watch(hojeProvider);
    final parcelas = ref.watch(parcelasAtrasadasProvider);
    final cobrados = ref.watch(cobradosProvider);
    const c = carteiraPlanosDemo;
    final mensal = c.contratos * c.mensalidadeMedia;
    final emAtraso = parcelas.fold(0.0, (s, p) => s + p.total);
    final porFaixa = {for (final f in FaixaAtraso.values) f: parcelas.where((p) => FaixaAtraso.de(p.dias(hoje)) == f).fold(0.0, (s, p) => s + p.total)};
    final maior = porFaixa.values.fold(1.0, (a, b) => a > b ? a : b);
    final lista = [for (final p in parcelas) if (_faixa == 0 || FaixaAtraso.de(p.dias(hoje)).index == _faixa - 1) p]..sort((a, b) => a.dias(hoje).compareTo(b.dias(hoje)));

    return TelaPadrao(
      titulo: 'Mensalidades dos planos',
      subtitulo: '${Formato.inteiro(c.contratos)} contratos ativos',
      passos: MensalidadesTela.passos,
      filhos: [
        Grade(
          maxColunas: 4,
          larguraMinima: 200,
          filhos: [
            CartaoIndicador(rotulo: 'Receita mensal da carteira', valor: Formato.moedaCurta(mensal), icone: Icons.autorenew_rounded, detalhe: 'Média de ${Formato.moeda(c.mensalidadeMedia)} por contrato'),
            CartaoIndicador(rotulo: 'Adimplência', valor: Formato.porcento(c.adimplencia, casas: 0), icone: Icons.verified_outlined, cor: Cores.sucesso),
            CartaoIndicador(rotulo: 'Em atraso', valor: Formato.moedaCurta(emAtraso), icone: Icons.warning_amber_rounded, cor: Cores.perigo, detalhe: Formato.plural(parcelas.length, 'contrato')),
            CartaoIndicador(rotulo: 'Já avisados', valor: Formato.inteiro(cobrados.length), icone: Icons.mark_chat_read_outlined, detalhe: 'Nesta sessão'),
          ],
        ),
        AlvoAjuda(
          id: 'faixas',
          child: Secao(
            titulo: 'Atraso por faixa',
            child: BarrasHorizontais(
              larguraRotulo: 150,
              itens: [
                for (final e in porFaixa.entries)
                  ItemGrafico(e.key.rotulo, e.value / maior, texto: Formato.moeda(e.value, casas: 0), cor: e.key.index >= 2 ? Cores.perigo : Cores.alerta),
              ],
            ),
          ),
        ),
        BarraFiltros(
          dica: 'Buscar titular ou contrato',
          aoBuscar: (_) {},
          rapidos: const [FiltroRapido('Todos'), FiltroRapido('1 a 30 dias'), FiltroRapido('31 a 60 dias'), FiltroRapido('61 a 90 dias')],
          rapidoAtual: _faixa > 3 ? 0 : _faixa,
          aoMudarRapido: (v) => setState(() => _faixa = v),
        ),
        AlvoAjuda(
          id: 'lista',
          child: ListaCartoes<ParcelaAtrasada>(
            itens: lista,
            cartao: (p) {
              final d = p.dias(hoje);
              return CartaoItem(
                inicio: const Icon(Icons.family_restroom_rounded, color: Cores.alerta),
                titulo: '${p.contrato} · ${p.titular}',
                subtitulo: '${p.plano} · ${Formato.plural(p.parcelas, 'parcela')} de ${Formato.moeda(p.valor)} · venceu em ${Formato.data(p.vencimento)}${p.telefone == null ? '' : ' · ${p.telefone}'}',
                alerta: (texto: '$d dias', cor: d > 60 ? Cores.perigo : Cores.alerta),
                explicacaoAlerta: 'Atraso desde ${Formato.data(p.vencimento)}. Com mais de 90 dias, o contrato pode ser suspenso pelas regras do plano.',
                etiquetas: [if (cobrados.contains(p.contrato)) const Etiqueta('Mensagem copiada', cor: Cores.sucesso)],
                direita: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(Formato.moeda(p.total), style: Theme.of(context).textTheme.titleMedium),
                    TextButton(
                      onPressed: () async {
                        await Clipboard.setData(ClipboardData(
                          text: 'Olá, ${p.titular.split(' ').first}. A mensalidade do seu ${p.plano.toLowerCase()} (contrato ${p.contrato}) está em aberto desde ${Formato.data(p.vencimento)}, '
                              'no valor de ${Formato.moeda(p.total)}. Para manter a cobertura em dia, responda esta mensagem que enviamos o boleto ou o Pix.',
                        ));
                        ref.read(cobradosProvider.notifier).marcar([p.contrato]);
                        if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Mensagem de cobrança copiada.')));
                      },
                      child: const Text('Copiar mensagem'),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
