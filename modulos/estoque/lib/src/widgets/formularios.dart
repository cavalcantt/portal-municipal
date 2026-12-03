import 'package:cadastros/cadastros.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nucleo/nucleo.dart';
import 'package:nucleo_ui/nucleo_ui.dart';

import '../dados/providers.dart';
import '../dominio/motor.dart';
import 'comprovante.dart';
import 'pegue_lotes.dart';

enum _Modo { entrada, saida, transferencia, ajuste }

Future<void> abrirEntrada(BuildContext context, WidgetRef ref, {String? item}) => _abrir(context, ref, _Modo.entrada, item);
Future<void> abrirSaida(BuildContext context, WidgetRef ref, {String? item}) => _abrir(context, ref, _Modo.saida, item);
Future<void> abrirTransferencia(BuildContext context, WidgetRef ref, {String? item}) => _abrir(context, ref, _Modo.transferencia, item);
Future<void> abrirAjuste(BuildContext context, WidgetRef ref, {String? item}) => _abrir(context, ref, _Modo.ajuste, item);

Future<void> _abrir(BuildContext context, WidgetRef ref, _Modo modo, String? item) {
  final chave = GlobalKey<_FormularioState>();
  final (titulo, subtitulo, botao) = switch (modo) {
    _Modo.entrada => ('Entrada de material', 'Compra, doação ou devolução. Leia a chave da NF-e para preencher sozinho.', 'Dar entrada'),
    _Modo.saida => ('Saída de material', 'Para um setor. O sistema escolhe o lote que vence primeiro.', 'Lançar saída'),
    _Modo.transferencia => ('Transferência entre locais', 'Leva o material de um local para outro, com os mesmos lotes.', 'Transferir'),
    _Modo.ajuste => ('Ajuste de saldo', 'Corrige o saldo de um local. Sempre com o motivo.', 'Ajustar'),
  };
  return mostrarModal<void>(
    context,
    titulo: titulo,
    subtitulo: subtitulo,
    conteudo: (_) => _Formulario(key: chave, modo: modo, itemInicial: item),
    acoes: (ctx) => [
      TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancelar')),
      FilledButton(
        onPressed: () {
          final antes = ref.read(lancamentosProvider).length;
          final msg = chave.currentState?.confirmar(ref);
          if (msg == null) return;
          Navigator.pop(ctx);
          final novos = ref.read(lancamentosProvider);
          // celular: comprovante em ticket; computador: o aviso de sempre
          if (MediaQuery.sizeOf(context).width < Quebra.celular && novos.length > antes) {
            mostrarComprovante(context, ref, novos.last);
          } else {
            ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
          }
        },
        child: Text(botao),
      ),
    ],
  );
}

class _Formulario extends ConsumerStatefulWidget {
  const _Formulario({super.key, required this.modo, this.itemInicial});
  final _Modo modo;
  final String? itemInicial;

  @override
  ConsumerState<_Formulario> createState() => _FormularioState();
}

/// Lote e validade são lidos na embalagem, não adivinhados pelo sistema.
const _avisoLote = 'Este material é controlado por lote: leia o lote e a validade na embalagem e preencha abaixo.';

class _FormularioState extends ConsumerState<_Formulario> {
  late String? _item = widget.itemInicial;
  String _local = 'ALM';
  String _destino = 'PRE';
  String? _setor = 'OPE';
  final _qtd = TextEditingController(text: '1');
  final _custo = TextEditingController();
  final _lote = TextEditingController();
  final _doc = TextEditingController();
  final _motivo = TextEditingController();
  DateTime? _validade;
  String? _erro;
  String? _aviso;

  @override
  void dispose() {
    for (final c in [_qtd, _custo, _lote, _doc, _motivo]) {
      c.dispose();
    }
    super.dispose();
  }

  // o parser dos cadastros entende "1.234,50", "13,5" e "13.50"; o que
  // havia aqui apagava o ponto e transformava 13.50 em 1350
  double? _num(TextEditingController c) => numero(c.text);

  /// Simula a leitura da chave da NF-e: preenche o item abaixo do mínimo, a
  /// quantidade sugerida e o custo. Lote e validade continuam em branco, que
  /// é onde eles estão na vida real: impressos na embalagem.
  void _lerNota() {
    final cad = ref.read(cadastrosProvider);
    final motor = ref.read(motorProvider);
    final hoje = ref.read(hojeProvider);
    final alvo = ref.read(alertasProvider).where((a) => a.tipo == TipoAlerta.abaixoMinimo || a.tipo == TipoAlerta.semSaldo).map((a) => a.item).firstOrNull ?? cad.itens.first.codigo;
    final i = cad.item(alvo)!;
    setState(() {
      _item = alvo;
      final sug = motor.sugestaoCompra(alvo, hoje: hoje);
      _qtd.text = Formato.quantidade(sug > 0 ? sug : (i.maximo > 0 ? i.maximo : 10));
      _custo.text = Formato.decimal(i.custoReferencia, casas: 2);
      _doc.text = 'NF ${18900 + DateTime.now().second}';
      // lote e validade não vêm da chave da nota: estão impressos na
      // embalagem. Quem recebe lê e digita — inventar aqui é criar validade
      // falsa no estoque
      _erro = null;
      _aviso = i.controle == ControleItem.loteValidade ? _avisoLote : null;
    });
  }

  /// Lança e devolve a mensagem de sucesso; nulo se algo impediu (o erro aparece na tela).
  String? confirmar(WidgetRef ref) {
    final cad = ref.read(cadastrosProvider);
    final item = _item == null ? null : cad.item(_item!);
    final q = _num(_qtd);
    if (item == null) return _falhar('Escolha o item pelo código ou pela descrição.');
    if (q == null || (widget.modo != _Modo.ajuste && q <= 0)) return _falhar('Informe a quantidade.');
    final l = ref.read(acoesEstoqueProvider);
    try {
      switch (widget.modo) {
        case _Modo.entrada:
          final custo = _num(_custo);
          if (custo == null) return _falhar('Informe o custo unitário da nota.');
          l.entrada(
            item: item.codigo,
            local: _local,
            quantidade: q,
            custoUnitario: custo,
            lote: _lote.text.trim().isEmpty ? null : _lote.text.trim(),
            validade: _validade,
            documento: _doc.text.trim().isEmpty ? null : _doc.text.trim(),
          );
          return 'Entrada de ${Formato.quantidade(q)} ${item.unidade} de ${item.descricao}.';
        case _Modo.saida:
          final ms = l.saida(item: item.codigo, local: _local, quantidade: q, setor: _setor, motivo: _motivo.text.trim().isEmpty ? 'Uso do setor' : _motivo.text.trim());
          final lotes = ms.map((m) => m.lote).whereType<String>().join(', ');
          return 'Saída de ${Formato.quantidade(q)} ${item.unidade}${lotes.isEmpty ? '' : ' (lotes $lotes)'}.';
        case _Modo.transferencia:
          l.transferir(item: item.codigo, origem: _local, destino: _destino, quantidade: q);
          return 'Transferido ${Formato.quantidade(q)} ${item.unidade} para ${cad.local(_destino)?.nome}.';
        case _Modo.ajuste:
          l.ajustar(item: item.codigo, local: _local, diferenca: q, justificativa: _motivo.text);
          return 'Ajuste de ${q > 0 ? '+' : ''}${Formato.quantidade(q)} lançado.';
      }
    } on SaldoInsuficiente catch (e) {
      return _falhar('Saldo insuficiente: pedido ${Formato.quantidade(e.pedido)}, disponível ${Formato.quantidade(e.disponivel)} (sem contar lotes vencidos).');
    } on ArgumentError catch (e) {
      return _falhar('${e.message}');
    }
  }

  String? _falhar(String msg) {
    setState(() {
      _erro = msg;
      _aviso = null;
    });
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final cad = ref.watch(cadastrosProvider);
    final motor = ref.watch(motorProvider);
    final hoje = ref.watch(hojeProvider);
    final item = _item == null ? null : cad.item(_item!);
    final t = Theme.of(context).textTheme;
    final entrada = widget.modo == _Modo.entrada;

    DropdownButtonFormField<String> local(String rotulo, String valor, ValueChanged<String> mudar) => DropdownButtonFormField<String>(
      isExpanded: true,
      initialValue: valor,
      decoration: InputDecoration(labelText: rotulo),
      items: [for (final l in cad.locais) DropdownMenuItem(value: l.codigo, child: Text(l.rotulo))],
      onChanged: (v) => setState(() => mudar(v ?? valor)),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (entrada) ...[
          OutlinedButton.icon(onPressed: _lerNota, icon: const Icon(Icons.qr_code_scanner_rounded, size: 18), label: const Text('Ler chave da NF-e (preenche sozinho)')),
          const SizedBox(height: Espaco.g),
        ],
        Autocomplete<ItemCadastro>(
          key: ValueKey(_item),
          initialValue: TextEditingValue(text: item?.rotulo ?? ''),
          displayStringForOption: (i) => i.rotulo,
          optionsBuilder: (v) {
            return cad.itens.where((i) => i.ativo && RegrasCadastro.corresponde(i, v.text)).take(12);
          },
          onSelected: (i) => setState(() {
            _item = i.codigo;
            _erro = null;
            _aviso = widget.modo == _Modo.entrada && i.controle == ControleItem.loteValidade ? _avisoLote : null;
          }),
          fieldViewBuilder: (context, ctrl, foco, enviar) => TextField(
            controller: ctrl,
            focusNode: foco,
            decoration: const InputDecoration(labelText: 'Item (código ou descrição)', prefixIcon: Icon(Icons.search_rounded)),
          ),
        ),
        if (item != null) ...[
          const SizedBox(height: Espaco.p),
          Text(
            'Saldo em ${cad.local(_local)?.nome}: ${Formato.quantidade(motor.disponivel(item.codigo, _local, hoje: hoje))} ${item.unidade} disponível · ${item.controle.rotulo}',
            style: t.bodySmall,
          ),
        ],
        const SizedBox(height: Espaco.g),
        Row(
          children: [
            Expanded(child: local(entrada ? 'Local de entrada' : 'Local de origem', _local, (v) => _local = v)),
            if (widget.modo == _Modo.transferencia) ...[const SizedBox(width: Espaco.m), Expanded(child: local('Destino', _destino, (v) => _destino = v))],
            if (widget.modo == _Modo.saida) ...[
              const SizedBox(width: Espaco.m),
              Expanded(
                child: DropdownButtonFormField<String>(
                  isExpanded: true,
                  initialValue: _setor,
                  decoration: const InputDecoration(labelText: 'Setor que recebe'),
                  items: [for (final s in cad.setores) DropdownMenuItem(value: s.codigo, child: Text(s.nome))],
                  onChanged: (v) => setState(() => _setor = v),
                ),
              ),
            ],
          ],
        ),
        const SizedBox(height: Espaco.g),
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _qtd,
                onChanged: (_) => setState(() {}),
                keyboardType: const TextInputType.numberWithOptions(decimal: true, signed: true),
                decoration: InputDecoration(labelText: widget.modo == _Modo.ajuste ? 'Diferença (use - para tirar)' : 'Quantidade', suffixText: item?.unidade),
              ),
            ),
            if (entrada) ...[
              const SizedBox(width: Espaco.m),
              Expanded(
                child: TextField(
                  controller: _custo,
                  decoration: const InputDecoration(labelText: 'Custo unitário', prefixText: 'R\$ '),
                ),
              ),
            ],
          ],
        ),
        // qual caixa pegar: o lote que vence primeiro (e o vencido que não pode sair)
        if (item != null && (widget.modo == _Modo.saida || widget.modo == _Modo.transferencia))
          PegueLotes(item: item.codigo, local: _local, quantidade: double.tryParse(_qtd.text.replaceAll(',', '.')) ?? 0),
        if (entrada) ...[
          const SizedBox(height: Espaco.g),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _doc,
                  decoration: const InputDecoration(labelText: 'Nota fiscal'),
                ),
              ),
              if (item?.controle != ControleItem.quantidade) ...[
                const SizedBox(width: Espaco.m),
                Expanded(
                  child: TextField(
                    controller: _lote,
                    decoration: InputDecoration(labelText: item?.controle == ControleItem.serie ? 'Série (base)' : 'Lote'),
                  ),
                ),
              ],
              if (item?.controle == ControleItem.loteValidade) ...[
                const SizedBox(width: Espaco.m),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () async {
                      final d = await showDatePicker(context: context, firstDate: hoje, lastDate: DateTime(hoje.year + 5), initialDate: _validade ?? hoje.add(const Duration(days: 180)));
                      if (d != null) setState(() => _validade = d);
                    },
                    icon: const Icon(Icons.event_outlined, size: 18),
                    label: Text(_validade == null ? 'Validade' : 'Vence ${Formato.data(_validade!)}'),
                  ),
                ),
              ],
            ],
          ),
        ],
        if (widget.modo == _Modo.saida || widget.modo == _Modo.ajuste) ...[
          const SizedBox(height: Espaco.g),
          Builder(
            builder: (context) {
              final cfg = ref.watch(configuracaoProvider);
              final opcoes = widget.modo == _Modo.ajuste ? cfg.motivosAjuste : cfg.motivosSaida;
              if (_motivo.text.isEmpty) _motivo.text = opcoes.first;
              return DropdownButtonFormField<String>(
                isExpanded: true,
                initialValue: opcoes.contains(_motivo.text) ? _motivo.text : opcoes.first,
                decoration: const InputDecoration(labelText: 'Motivo'),
                items: [for (final m in opcoes) DropdownMenuItem(value: m, child: Text(m))],
                onChanged: (v) => setState(() => _motivo.text = v ?? _motivo.text),
              );
            },
          ),
        ],
        if (_aviso != null) ...[const SizedBox(height: Espaco.g), Aviso(titulo: 'Confira na embalagem', texto: _aviso!, cor: Cores.alerta, icone: Icons.inventory_2_outlined)],
        if (_erro != null) ...[const SizedBox(height: Espaco.g), Aviso(titulo: 'Não deu para lançar', texto: _erro!, cor: Cores.perigo, icone: Icons.block_rounded)],
      ],
    );
  }
}
