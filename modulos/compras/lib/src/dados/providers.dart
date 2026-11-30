import 'dart:math';

import 'package:cadastros/cadastros.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nucleo/nucleo.dart';

import '../dominio/compras.dart';
import 'demo_compras.dart';

final requisicoesProvider = NotifierProvider<RequisicoesNotifier, List<Requisicao>>(RequisicoesNotifier.new);

class RequisicoesNotifier extends Notifier<List<Requisicao>> {
  @override
  List<Requisicao> build() {
    // quem está no galpão pede pelo app; chega aqui como requisição aberta
    final doGalpao = [
      for (final e in ref.watch(integracaoProvider))
        if (e is SolicitacaoCompra)
          Requisicao(
            codigo: 'RQ-APP${e.quando.millisecondsSinceEpoch % 10000}',
            setor: e.setor,
            solicitante: e.quem,
            data: e.quando,
            itens: [for (final i in e.itens) (item: i.codigo, quantidade: i.quantidade)],
            urgente: e.urgente,
            justificativa: e.motivo,
          ),
    ];
    return [...doGalpao.reversed, ...requisicoesDemo(ref.read(hojeProvider))];
  }

  String _proximo() => 'RQ-${(318 + state.length).toString().padLeft(4, '0')}';

  Requisicao criar({required String setor, required List<ItemPedido> itens, bool urgente = false, String? justificativa}) {
    final r = Requisicao(
      codigo: _proximo(),
      setor: setor,
      solicitante: ref.read(usuarioProvider)?.nome ?? 'Sistema',
      data: DateTime.now(),
      itens: itens,
      urgente: urgente,
      justificativa: justificativa,
    );
    state = [r, ...state];
    return r;
  }

  /// Junta as sugestões do estoque que ainda não estão em nenhuma requisição
  /// aberta numa requisição só, marcada como automática.
  Requisicao? gerarDasSugestoes(List<NecessidadeCompra> necessidades) {
    final jaPedidos = {
      for (final r in state)
        if (r.situacao == SituacaoRequisicao.aberta || r.situacao == SituacaoRequisicao.emCotacao) ...r.itens.map((i) => i.item),
      for (final p in ref.read(pedidosProvider))
        if (p.etapa != EtapaPedido.recebido) ...p.linhas.map((l) => l.item),
    };
    final itens = [
      for (final n in necessidades)
        if (!jaPedidos.contains(n.item) && n.quantidade > 0) (item: n.item, quantidade: n.quantidade),
    ];
    if (itens.isEmpty) return null;
    final r = Requisicao(codigo: _proximo(), setor: 'ADM', solicitante: 'Sistema (estoque abaixo do mínimo)', data: DateTime.now(), itens: itens, automatica: true);
    state = [r, ...state];
    return r;
  }

  void recusar(String codigo) => state = [for (final r in state) r.codigo == codigo ? r.comSituacao(SituacaoRequisicao.recusada) : r];

  /// Manda a requisição para cotação: o sistema pede preço aos fornecedores
  /// habituais de cada item (na demonstração, as respostas chegam na hora).
  Cotacao cotar(String codigo) {
    final r = state.firstWhere((x) => x.codigo == codigo);
    final cot = ref.read(cotacoesProvider.notifier).abrir(r.itens, requisicoes: [r.codigo]);
    state = [for (final x in state) x.codigo == codigo ? x.comSituacao(SituacaoRequisicao.emCotacao) : x];
    return cot;
  }

  void marcarAtendidas(List<String> codigos) => state = [for (final r in state) codigos.contains(r.codigo) ? r.comSituacao(SituacaoRequisicao.atendida) : r];
}

final cotacoesProvider = NotifierProvider<CotacoesNotifier, List<Cotacao>>(CotacoesNotifier.new);

class CotacoesNotifier extends Notifier<List<Cotacao>> {
  @override
  List<Cotacao> build() => cotacoesDemo(ref.read(hojeProvider));

  Cotacao abrir(List<ItemPedido> itens, {List<String> requisicoes = const []}) {
    final cad = ref.read(cadastrosProvider);
    final rnd = Random(itens.fold<int>(state.length, (s, i) => s + i.item.hashCode));
    final fornecedores = <String>{
      for (final i in itens) ...?cad.item(i.item)?.fornecedores,
      for (final i in itens)
        for (final f in cad.fornecedores)
          if (f.categorias.contains(cad.item(i.item)?.categoria.prefixo)) f.codigo,
    };
    final propostas = [
      for (final f in fornecedores.take(3))
        Proposta(
          fornecedor: f,
          prazoDias: cad.fornecedor(f)?.prazoEntregaDias ?? 5,
          frete: rnd.nextBool() ? 0 : 35 + rnd.nextInt(60).toDouble(),
          precos: {
            for (final i in itens)
              if (cad.fornecedor(f)?.categorias.contains(cad.item(i.item)?.categoria.prefixo) ?? false)
                i.item: double.parse(((cad.item(i.item)?.custoReferencia ?? 10) * (0.9 + rnd.nextDouble() * .22)).toStringAsFixed(2)),
          },
        ),
    ];
    final c = Cotacao(codigo: 'COT-${(31 + state.length).toString().padLeft(3, '0')}', data: DateTime.now(), itens: itens, propostas: propostas, requisicoes: requisicoes);
    state = [c, ...state];
    return c;
  }

  /// Cotação nova, sem preços: os fornecedores recebem o pedido (WhatsApp) e
  /// as respostas são lançadas depois.
  Cotacao criar({required List<ItemPedido> itens, required List<String> fornecedores, DateTime? responderAte, String? observacao}) {
    if (itens.isEmpty) throw ArgumentError('Escolha pelo menos um item');
    if (fornecedores.isEmpty) throw ArgumentError('Escolha pelo menos um fornecedor');
    final cad = ref.read(cadastrosProvider);
    final c = Cotacao(
      codigo: 'COT-${(31 + state.length).toString().padLeft(3, '0')}',
      data: DateTime.now(),
      itens: itens,
      prazoResposta: responderAte,
      observacao: observacao,
      propostas: [for (final f in fornecedores) Proposta(fornecedor: f, precos: const {}, prazoDias: cad.fornecedor(f)?.prazoEntregaDias ?? 5)],
    );
    state = [c, ...state];
    return c;
  }

  void _trocar(String codigo, Cotacao Function(Cotacao) f) => state = [for (final c in state) c.codigo == codigo ? f(c) : c];

  void marcarEnviada(String codigo, String fornecedor) => _trocar(codigo, (c) => c.comProposta(c.propostas.firstWhere((p) => p.fornecedor == fornecedor).copyWith(enviadaEm: DateTime.now())));

  void registrarResposta(String codigo, String fornecedor, {required Map<String, double> precos, required int prazoDias, double frete = 0}) {
    if (precos.values.any((v) => v <= 0)) throw ArgumentError('Preço precisa ser maior que zero');
    _trocar(codigo, (c) => c.comProposta(c.propostas.firstWhere((p) => p.fornecedor == fornecedor).copyWith(precos: precos, prazoDias: prazoDias, frete: frete, respondidaEm: DateTime.now())));
  }

  /// Fecha a cotação e gera um pedido para cada fornecedor vencedor.
  List<PedidoCompra> fechar(String codigo) {
    final c = state.firstWhere((x) => x.codigo == codigo);
    final venc = c.vencedores();
    final porFornecedor = <String, List<LinhaPedido>>{};
    for (final i in c.itens) {
      final f = venc[i.item];
      if (f == null) continue;
      final preco = c.propostas.firstWhere((p) => p.fornecedor == f).precos[i.item]!;
      porFornecedor.putIfAbsent(f, () => []).add((item: i.item, quantidade: i.quantidade, preco: preco));
    }
    final pedidos = [
      for (final e in porFornecedor.entries)
        ref.read(pedidosProvider.notifier).emitir(fornecedor: e.key, linhas: e.value, cotacao: c.codigo, prazoDias: c.propostas.firstWhere((p) => p.fornecedor == e.key).prazoDias),
    ];
    state = [for (final x in state) x.codigo == codigo ? x.fechar() : x];
    ref.read(requisicoesProvider.notifier).marcarAtendidas(c.requisicoes);
    return pedidos;
  }
}

final pedidosProvider = NotifierProvider<PedidosNotifier, List<PedidoCompra>>(PedidosNotifier.new);

class PedidosNotifier extends Notifier<List<PedidoCompra>> {
  @override
  List<PedidoCompra> build() => pedidosDemo(ref.read(hojeProvider));

  PedidoCompra emitir({required String fornecedor, required List<LinhaPedido> linhas, String? cotacao, int prazoDias = 5}) {
    final agora = DateTime.now();
    final p = PedidoCompra(
      codigo: 'PC-${(420 + state.length).toString().padLeft(4, '0')}',
      fornecedor: fornecedor,
      linhas: linhas,
      emissao: agora,
      previsao: agora.add(Duration(days: prazoDias)),
      cotacao: cotacao,
    );
    state = [p, ...state];
    return p;
  }

  /// Quem pode aprovar: acima da alçada, só a diretoria.
  bool podeAprovar(PedidoCompra p) {
    final u = ref.read(usuarioProvider);
    if (u == null) return false;
    if (RegrasCompra.precisaDiretoria(p)) return u.cargo == Cargo.diretoria || u.cargo == Cargo.administrador;
    return u.cargo == Cargo.diretoria || u.cargo == Cargo.gerente || u.cargo == Cargo.comprador || u.cargo == Cargo.administrador;
  }

  void avancar(String codigo) {
    final p = state.firstWhere((x) => x.codigo == codigo);
    if (p.etapa == EtapaPedido.emitido && !podeAprovar(p)) {
      throw StateError('Pedido acima de R\$ ${RegrasCompra.alcadaDiretoria.toStringAsFixed(0)}: precisa da aprovação da diretoria');
    }
    if (p.etapa == EtapaPedido.enviado) throw StateError('Use "Receber" para dar entrada da nota');
    state = [for (final x in state) x.codigo == codigo ? x.avancar(quem: ref.read(usuarioProvider)?.nome) : x];
  }

  /// Recebe o pedido: confere a nota e avisa o Estoque (entrada) e o
  /// Financeiro (conta a pagar) pelo evento de integração.
  /// [lotes] traz, por código de item, o lote e a validade lidos na
  /// embalagem. Material controlado por lote não é recebido sem os dois:
  /// estoque com validade inventada mente na tela de vencimentos.
  void receber(String codigo, {required String notaFiscal, String local = 'ALM', Map<String, LoteRecebido> lotes = const {}}) {
    final p = state.firstWhere((x) => x.codigo == codigo);
    if (p.etapa != EtapaPedido.enviado) throw StateError('Só dá para receber um pedido já enviado ao fornecedor');
    if (notaFiscal.trim().isEmpty) throw StateError('Informe a nota fiscal do recebimento');
    final cad = ref.read(cadastrosProvider);
    for (final l in p.linhas) {
      if (cad.item(l.item)?.controle != ControleItem.loteValidade) continue;
      final r = lotes[l.item];
      if (r == null || r.lote.trim().isEmpty) throw StateError('Informe o lote e a validade de ${cad.item(l.item)?.rotulo ?? l.item}');
    }
    final agora = DateTime.now();
    state = [for (final x in state) x.codigo == codigo ? x.avancar(notaFiscal: notaFiscal, quando: agora) : x];
    ref
        .read(notificacoesProvider.notifier)
        .avisar(
          tipo: TipoNotificacao.chegou,
          titulo: 'Chegou: ${p.codigo} · ${cad.fornecedor(p.fornecedor)?.nomeFantasia ?? p.fornecedor}',
          texto: '${p.linhas.length} itens com a $notaFiscal. A entrada já foi lançada; confira e guarde nas prateleiras.',
          paraModulo: 'almoxarifado',
          rota: '/estoque/movimentacoes',
        );
    ref
        .read(integracaoProvider.notifier)
        .publicar(
          RecebimentoCompra(
            quando: agora,
            quem: ref.read(usuarioProvider)?.nome ?? 'Sistema',
            pedido: p.codigo,
            fornecedor: p.fornecedor,
            localDestino: local,
            notaFiscal: notaFiscal,
            vencimento: agora.add(const Duration(days: 28)),
            itens: [
              for (final l in p.linhas)
                ItemEvento(
                  codigo: l.item,
                  quantidade: l.quantidade,
                  custoUnitario: l.preco,
                  lote: lotes[l.item]?.lote.trim(),
                  validade: lotes[l.item]?.validade,
                ),
            ],
          ),
        );
  }
}
