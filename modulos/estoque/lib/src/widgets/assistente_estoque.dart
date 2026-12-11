import 'package:cadastros/cadastros.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:nucleo/nucleo.dart';
import 'package:nucleo_ui/nucleo_ui.dart';

import '../dados/providers.dart';
import '../dominio/assistente.dart';
import '../dominio/motor.dart';
import '../dominio/movimento.dart';
import 'apoio.dart';

/// A resposta pronta para a tela.
typedef Resposta = ({String texto, List<({String titulo, String detalhe})> linhas, String? caminho, String? rotuloCaminho});

/// Pergunte ao estoque: a pessoa escreve em português e a resposta sai dos
/// dados de agora (saldos, mínimos, validade e movimentos). Nada é inventado:
/// cada resposta mostra as linhas que a sustentam.
///
/// No celular abre como folha que sobe de baixo; no computador, como janela.
/// Em ambos a conversa rola no meio e o campo fica sempre embaixo.
Future<void> abrirAssistenteEstoque(BuildContext context, WidgetRef ref) {
  if (MediaQuery.sizeOf(context).width < Quebra.celular) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
      builder: (_) => const FractionallySizedBox(heightFactor: .88, child: _Assistente()),
    );
  }
  return showDialog<void>(
    context: context,
    builder: (_) => Dialog(
      backgroundColor: Colors.white,
      insetPadding: const EdgeInsets.all(Espaco.xg),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      clipBehavior: Clip.antiAlias,
      child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 560, maxHeight: 680), child: const _Assistente()),
    ),
  );
}

const _sugestoes = [AssuntoPergunta.falta, AssuntoPergunta.valor, AssuntoPergunta.validade, AssuntoPergunta.parado, AssuntoPergunta.hoje];

class _Assistente extends ConsumerStatefulWidget {
  const _Assistente();

  @override
  ConsumerState<_Assistente> createState() => _AssistenteState();
}

class _AssistenteState extends ConsumerState<_Assistente> {
  final _campo = TextEditingController();
  final _foco = FocusNode();
  final _rolagem = ScrollController();
  final _conversa = <({bool minha, String texto, Resposta? resposta})>[];
  bool _pensando = false;

  @override
  void initState() {
    super.initState();
    _campo.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _campo.dispose();
    _foco.dispose();
    _rolagem.dispose();
    super.dispose();
  }

  /// Toque numa sugestão: a pergunta vai para o campo, pronta para enviar.
  void _sugerir(String pergunta) {
    _campo.value = TextEditingValue(
      text: pergunta,
      selection: TextSelection.collapsed(offset: pergunta.length),
    );
    _foco.requestFocus();
  }

  void _descer() => WidgetsBinding.instance.addPostFrameCallback((_) {
    if (_rolagem.hasClients) _rolagem.animateTo(_rolagem.position.maxScrollExtent, duration: const Duration(milliseconds: 280), curve: Curves.easeOutCubic);
  });

  Future<void> _perguntar() async {
    final pergunta = _campo.text.trim();
    if (pergunta.isEmpty || _pensando) return;
    setState(() {
      _conversa.add((minha: true, texto: pergunta, resposta: null));
      _campo.clear();
      _pensando = true;
    });
    _descer();
    final r = responder(pergunta, cadastros: ref.read(cadastrosProvider), motor: ref.read(motorProvider), alertas: ref.read(alertasProvider), hoje: ref.read(hojeProvider));
    // um respiro para a resposta não pular na tela (sem animações, responde direto)
    if (!MediaQuery.disableAnimationsOf(context)) await Future<void>.delayed(const Duration(milliseconds: 450));
    if (!mounted) return;
    setState(() {
      _conversa.add((minha: false, texto: r.texto, resposta: r));
      _pensando = false;
    });
    _descer();
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final cor = Theme.of(context).colorScheme.primary;
    final vazio = _conversa.isEmpty;
    final podeEnviar = _campo.text.trim().isNotEmpty && !_pensando;

    return Column(
      children: [
        // cabeçalho
        Padding(
          padding: const EdgeInsets.fromLTRB(Espaco.g, Espaco.g, Espaco.p, Espaco.m),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(color: cor.withValues(alpha: .10), shape: BoxShape.circle),
                child: Icon(Icons.auto_awesome_rounded, color: cor, size: 20),
              ),
              const SizedBox(width: Espaco.m),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Pergunte ao estoque', style: t.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
                    Text('Respondo pelo que está registrado agora', style: t.bodySmall),
                  ],
                ),
              ),
              IconButton(tooltip: 'Fechar', onPressed: () => Navigator.of(context).maybePop(), icon: const Icon(Icons.close_rounded)),
            ],
          ),
        ),
        const Divider(height: 1),

        // conversa (ou as sugestões, antes da primeira pergunta)
        Expanded(
          child: vazio
              ? ListView(
                  padding: const EdgeInsets.fromLTRB(Espaco.g, Espaco.xg, Espaco.g, Espaco.g),
                  children: [
                    Text('O que você quer saber?', style: t.titleLarge?.copyWith(fontWeight: FontWeight.w800)),
                    const SizedBox(height: 4),
                    Text('Toque numa pergunta para usar, ou escreva do seu jeito embaixo.', style: t.bodyMedium?.copyWith(color: Cores.textoSuave)),
                    const SizedBox(height: Espaco.g),
                    for (final a in _sugestoes) ...[_Sugestao(texto: a.texto, aoTocar: () => _sugerir(a.texto)), const SizedBox(height: Espaco.p)],
                  ],
                )
              : ListView(
                  controller: _rolagem,
                  padding: const EdgeInsets.fromLTRB(Espaco.g, Espaco.g, Espaco.g, Espaco.m),
                  children: [
                    for (final fala in _conversa)
                      if (fala.minha)
                        Align(
                          alignment: Alignment.centerRight,
                          child: Container(
                            margin: const EdgeInsets.only(bottom: Espaco.m, left: Espaco.xg),
                            padding: const EdgeInsets.symmetric(horizontal: Espaco.g, vertical: Espaco.m - 2),
                            decoration: BoxDecoration(
                              color: cor,
                              borderRadius: const BorderRadius.only(topLeft: Radius.circular(18), topRight: Radius.circular(18), bottomLeft: Radius.circular(18), bottomRight: Radius.circular(6)),
                            ),
                            child: Text(fala.texto, style: t.bodyMedium?.copyWith(color: Colors.white)),
                          ),
                        )
                      else
                        _Resposta(resposta: fala.resposta!),
                    if (_pensando)
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Container(
                          margin: const EdgeInsets.only(bottom: Espaco.m),
                          padding: const EdgeInsets.symmetric(horizontal: Espaco.g, vertical: Espaco.m),
                          decoration: BoxDecoration(color: Cores.fundo, borderRadius: BorderRadius.circular(18)),
                          child: Text('Olhando o estoque...', style: t.bodySmall),
                        ),
                      ),
                  ],
                ),
        ),

        // sugestões rápidas depois da primeira pergunta
        if (!vazio)
          SizedBox(
            height: 46,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: Espaco.g),
              itemCount: _sugestoes.length,
              separatorBuilder: (_, _) => const SizedBox(width: Espaco.p),
              itemBuilder: (_, i) => Center(
                child: ActionChip(label: Text(_sugestoes[i].texto), onPressed: () => _sugerir(_sugestoes[i].texto)),
              ),
            ),
          ),

        // campo sempre embaixo, acima do teclado
        Padding(
          padding: EdgeInsets.fromLTRB(Espaco.g, Espaco.p, Espaco.g, Espaco.g + MediaQuery.viewInsetsOf(context).bottom),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _campo,
                  focusNode: _foco,
                  minLines: 1,
                  maxLines: 3,
                  textInputAction: TextInputAction.send,
                  onSubmitted: (_) => _perguntar(),
                  decoration: InputDecoration(
                    hintText: 'Escreva a sua pergunta',
                    filled: true,
                    fillColor: Cores.fundo,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(26), borderSide: BorderSide.none),
                    enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(26), borderSide: BorderSide.none),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(26),
                      borderSide: BorderSide(color: cor.withValues(alpha: .4)),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: Espaco.p),
              IconButton.filled(
                tooltip: 'Enviar pergunta',
                onPressed: podeEnviar ? _perguntar : null,
                style: IconButton.styleFrom(minimumSize: const Size(50, 50)),
                icon: const Icon(Icons.arrow_upward_rounded),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Sugestao extends StatelessWidget {
  const _Sugestao({required this.texto, required this.aoTocar});
  final String texto;
  final VoidCallback aoTocar;

  @override
  Widget build(BuildContext context) => Material(
    color: Cores.fundo,
    borderRadius: BorderRadius.circular(16),
    child: InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: aoTocar,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: Espaco.g, vertical: 14),
        child: Row(
          children: [
            Expanded(
              child: Text(texto, style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600)),
            ),
            const Icon(Icons.north_west_rounded, size: 18, color: Cores.textoFraco),
          ],
        ),
      ),
    ),
  );
}

/// A resposta: o texto, as linhas que sustentam e o caminho para ver tudo.
class _Resposta extends StatelessWidget {
  const _Resposta({required this.resposta});
  final Resposta resposta;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Container(
      margin: const EdgeInsets.only(bottom: Espaco.m, right: Espaco.xg),
      padding: const EdgeInsets.all(Espaco.g),
      decoration: BoxDecoration(color: Cores.fundo, borderRadius: BorderRadius.circular(Raio.g)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(resposta.texto, style: t.bodyLarge?.copyWith(fontWeight: FontWeight.w600)),
          if (resposta.linhas.isNotEmpty) ...[
            const SizedBox(height: Espaco.p),
            for (final l in resposta.linhas)
              Padding(
                padding: const EdgeInsets.only(bottom: 2),
                child: Row(
                  children: [
                    Expanded(child: Text(l.titulo, style: t.bodySmall)),
                    const SizedBox(width: Espaco.p),
                    Text(
                      l.detalhe,
                      style: t.bodySmall?.copyWith(fontWeight: FontWeight.w700, color: Cores.texto),
                    ),
                  ],
                ),
              ),
          ],
          if (resposta.caminho != null) ...[
            const SizedBox(height: Espaco.p),
            TextButton.icon(
              onPressed: () {
                // a resposta pode apontar para o Compras, que pode não estar no contrato
                if (resposta.caminho!.startsWith('/compras')) return irParaModulo(context, ModuloId.compras, resposta.caminho!);
                Navigator.of(context).maybePop();
                context.go(resposta.caminho!);
              },
              icon: const Icon(Icons.arrow_forward_rounded, size: 18),
              label: Text(resposta.rotuloCaminho ?? 'Ver'),
            ),
          ],
        ],
      ),
    );
  }
}

/// Monta a resposta: interpreta a pergunta e busca os números de agora.
Resposta responder(String pergunta, {required Cadastros cadastros, required MotorEstoque motor, required List<AlertaEstoque> alertas, required DateTime hoje}) {
  final lida = interpretarPergunta(pergunta, cadastros);
  switch (lida.assunto) {
    case AssuntoPergunta.valor:
      final porCategoria = <String, double>{};
      for (final i in cadastros.itens) {
        final v = motor.valorItem(i.codigo);
        if (v > 0) porCategoria[i.categoria.nome] = (porCategoria[i.categoria.nome] ?? 0) + v;
      }
      final ordenado = porCategoria.entries.toList()..sort((a, b) => b.value.compareTo(a.value));
      return (
        texto: 'Hoje o estoque vale ${Formato.moeda(motor.valorTotal)}, pelo custo médio.',
        linhas: [for (final e in ordenado.take(5)) (titulo: e.key, detalhe: Formato.moeda(e.value))],
        caminho: '/estoque/itens',
        rotuloCaminho: 'Ver os materiais',
      );

    case AssuntoPergunta.falta:
      final faltando = [
        for (final a in alertas)
          if (a.tipo == TipoAlerta.semSaldo || a.tipo == TipoAlerta.abaixoMinimo) a,
      ];
      if (faltando.isEmpty) return (texto: 'Nada abaixo do mínimo. O estoque está completo.', linhas: const [], caminho: null, rotuloCaminho: null);
      final sem = faltando.where((a) => a.tipo == TipoAlerta.semSaldo).length;
      return (
        texto: sem > 0 ? '${Formato.plural(faltando.length, 'item', 'itens')} para repor, $sem já sem nenhum.' : '${Formato.plural(faltando.length, 'item', 'itens')} abaixo do mínimo.',
        linhas: [
          for (final a in faltando.take(8))
            (titulo: cadastros.item(a.item)?.rotulo ?? a.item, detalhe: '${Formato.quantidade(motor.saldoItem(a.item))} de ${Formato.quantidade(cadastros.item(a.item)?.minimo ?? 0)}'),
        ],
        caminho: '/compras',
        rotuloCaminho: 'Cotar o que falta',
      );

    case AssuntoPergunta.validade:
      final lotes = [
        for (final s in motor.saldos)
          if (s.validade != null && (s.diasParaVencer(hoje) ?? 9999) <= 90) s,
      ]..sort((a, b) => a.validade!.compareTo(b.validade!));
      if (lotes.isEmpty) return (texto: 'Nenhum lote vence nos próximos 90 dias.', linhas: const [], caminho: null, rotuloCaminho: null);
      final vencidos = lotes.where((s) => (s.diasParaVencer(hoje) ?? 0) < 0).length;
      return (
        texto: vencidos > 0 ? '${Formato.plural(lotes.length, 'lote')} em atenção, $vencidos já vencidos.' : '${Formato.plural(lotes.length, 'lote')} vence em até 90 dias.',
        linhas: [
          for (final s in lotes.take(8))
            (
              titulo: cadastros.item(s.item)?.rotulo ?? s.item,
              detalhe: (s.diasParaVencer(hoje) ?? 0) < 0 ? 'venceu há ${-(s.diasParaVencer(hoje) ?? 0)} dias' : 'vence em ${s.diasParaVencer(hoje)} dias',
            ),
        ],
        caminho: '/estoque/validade',
        rotuloCaminho: 'Ver validade e lotes',
      );

    case AssuntoPergunta.parado:
      final parados = [
        for (final a in alertas)
          if (a.tipo == TipoAlerta.parado) a,
      ];
      if (parados.isEmpty) return (texto: 'Nada parado: tudo que está guardado teve movimento.', linhas: const [], caminho: null, rotuloCaminho: null);
      final valor = parados.fold(0.0, (s, a) => s + motor.valorItem(a.item));
      return (
        texto: '${Formato.plural(parados.length, 'item', 'itens')} sem giro, ${Formato.moeda(valor)} parados.',
        linhas: [for (final a in parados.take(8)) (titulo: cadastros.item(a.item)?.rotulo ?? a.item, detalhe: Formato.moeda(motor.valorItem(a.item)))],
        caminho: '/estoque/itens',
        rotuloCaminho: 'Ver os materiais',
      );

    case AssuntoPergunta.hoje:
      final doDia = [
        for (final m in motor.movimentos)
          if (m.quando.year == hoje.year && m.quando.month == hoje.month && m.quando.day == hoje.day) m,
      ];
      if (doDia.isEmpty) return (texto: 'Nenhum lançamento hoje ainda.', linhas: const [], caminho: null, rotuloCaminho: null);
      final entradas = doDia.where((m) => m.tipo == TipoMovimento.entrada).length;
      final saidas = doDia.where((m) => m.tipo == TipoMovimento.saida).length;
      return (
        texto: '${Formato.plural(doDia.length, 'lançamento')} hoje: $entradas de entrada e $saidas de saída.',
        linhas: [for (final m in doDia.reversed.take(8)) (titulo: cadastros.item(m.item)?.rotulo ?? m.item, detalhe: '${m.tipo.rotulo} · ${Formato.quantidade(m.quantidade)}')],
        caminho: '/estoque/movimentacoes',
        rotuloCaminho: 'Ver as movimentações',
      );

    case AssuntoPergunta.item:
      final i = cadastros.item(lida.item!)!;
      final saldo = motor.saldoItem(i.codigo);
      final porLocal = motor.saldoPorLocal(i.codigo);
      return (
        texto: saldo <= 0
            ? '${i.rotulo} está sem saldo.'
            : 'Tem ${Formato.quantidade(saldo)} ${i.unidade} de ${i.rotulo}${saldo < i.minimo ? ', abaixo do mínimo de ${Formato.quantidade(i.minimo)}' : ''}. '
                  'Dá ${Formato.moeda(motor.valorItem(i.codigo))} pelo custo médio.',
        linhas: [for (final e in porLocal.entries) (titulo: cadastros.local(e.key)?.nome ?? e.key, detalhe: '${Formato.quantidade(e.value)} ${i.unidade}')],
        caminho: '/estoque/itens',
        rotuloCaminho: 'Abrir os materiais',
      );

    case AssuntoPergunta.resumo:
      final repor = alertas.where((a) => a.tipo == TipoAlerta.semSaldo || a.tipo == TipoAlerta.abaixoMinimo).length;
      final vencendo = alertas.where((a) => a.tipo == TipoAlerta.vencendo || a.tipo == TipoAlerta.vencido).length;
      return (
        texto:
            '${lida.entendeu ? '' : 'Ainda não entendi essa. Do que sei agora: '}'
            'o estoque vale ${Formato.moeda(motor.valorTotal)}, '
            '${repor == 0 ? 'nada para repor' : '${Formato.plural(repor, 'item', 'itens')} para repor'} e '
            '${vencendo == 0 ? 'nada vencendo' : '${Formato.plural(vencendo, 'lote')} em validade'}.',
        linhas: const [],
        caminho: null,
        rotuloCaminho: null,
      );
  }
}
