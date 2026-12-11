import 'package:flutter/material.dart';

/// Retirada: a pessoa pede no balcão e leva na hora. Transferência: um
/// almoxarifado pede a outro e o material viaja ("em caminho").
enum TipoRequisicao {
  retirada('Retirada', Icons.back_hand_outlined),
  transferencia('Transferência', Icons.local_shipping_outlined);

  const TipoRequisicao(this.rotulo, this.icone);
  final String rotulo;
  final IconData icone;
}

enum SituacaoRequisicao {
  aguardandoAprovacao('Esperando o gestor'),
  aberta('Aberta'),
  emCaminho('Em caminho'),
  entregue('Entregue'),
  recebida('Recebida'),
  comDivergencia('Recebida com divergência'),
  recusada('Recusada');

  const SituacaoRequisicao(this.rotulo);
  final String rotulo;

  bool get encerrada => this == entregue || this == recebida || this == comDivergencia || this == recusada;
}

/// Por onde o pedido foi feito.
enum CanalPedido {
  balcao('Tablet do almoxarifado'),
  app('App da pessoa'),
  portal('Portal');

  const CanalPedido(this.rotulo);
  final String rotulo;
}

typedef ItemRequisicao = ({String item, double quantidade});

/// O que saiu de cada lote na baixa de uma transferência (viaja junto).
typedef LoteEnviado = ({String item, String? lote, DateTime? validade, double quantidade});

/// Um passo registrado: quem fez, quando e o quê.
typedef EtapaRequisicao = ({String rotulo, String quem, DateTime quando, String? texto});

/// Pedido de material a um almoxarifado. Nada sai sem ele: a retirada no
/// balcão e a transferência entre almoxarifados passam pela requisição.
@immutable
class RequisicaoEstoque {
  const RequisicaoEstoque({
    required this.codigo,
    required this.tipo,
    required this.origem,
    required this.itens,
    required this.solicitante,
    required this.criadaEm,
    required this.canal,
    this.destino,
    this.pessoa,
    this.empresa,
    this.setor,
    this.motivo,
    this.observacao,
    this.situacao = SituacaoRequisicao.aberta,
    this.atendidos = const {},
    this.enviados = const [],
    this.recebidos = const {},
    this.etapas = const [],
    this.divergencia,
    this.recebidoPor,
    this.kit,
  });

  final String codigo;
  final TipoRequisicao tipo;

  /// Almoxarifado que atende (de onde sai o material).
  final String origem;

  /// Almoxarifado que recebe (só na transferência).
  final String? destino;
  final List<ItemRequisicao> itens;

  /// Nome de quem pediu.
  final String solicitante;

  /// Código da pessoa (retirada pelo balcão ou app).
  final String? pessoa;

  /// Empresa (CNPJ) para quem é o consumo.
  final String? empresa;
  final String? setor;
  final DateTime criadaEm;
  final CanalPedido canal;

  /// Preenchido quando a pessoa retira de novo o mesmo item dentro do prazo
  /// (um dos motivos dos parâmetros; aparece como etiqueta).
  final String? motivo;
  final String? observacao;
  final SituacaoRequisicao situacao;

  /// Quanto o almoxarifado entregou ou mandou de cada item (pode ser menos que o pedido).
  final Map<String, double> atendidos;
  final List<LoteEnviado> enviados;

  /// Quanto chegou de cada item no destino.
  final Map<String, double> recebidos;
  final List<EtapaRequisicao> etapas;

  /// Quando chegou diferente do enviado: o motivo apontado por quem recebeu.
  final ({String motivo, String? observacao})? divergencia;

  /// Quem confirmou o recebimento na entrega (crachá encostado de novo).
  final String? recebidoPor;

  /// O kit que montou o pedido (quando foi por kit).
  final String? kit;

  double pedido(String item) => itens.where((i) => i.item == item).fold(0.0, (s, i) => s + i.quantidade);

  /// Itens em que o recebido não bate com o enviado (faltou).
  Map<String, double> get faltas => {
    for (final e in atendidos.entries)
      if ((recebidos[e.key] ?? e.value) < e.value - 1e-9) e.key: e.value - (recebidos[e.key] ?? e.value),
  };

  RequisicaoEstoque copyWith({
    SituacaoRequisicao? situacao,
    Map<String, double>? atendidos,
    List<LoteEnviado>? enviados,
    Map<String, double>? recebidos,
    EtapaRequisicao? etapa,
    ({String motivo, String? observacao})? divergencia,
    String? recebidoPor,
  }) => RequisicaoEstoque(
    codigo: codigo,
    tipo: tipo,
    origem: origem,
    destino: destino,
    itens: itens,
    solicitante: solicitante,
    pessoa: pessoa,
    empresa: empresa,
    setor: setor,
    criadaEm: criadaEm,
    canal: canal,
    motivo: motivo,
    observacao: observacao,
    situacao: situacao ?? this.situacao,
    atendidos: atendidos ?? this.atendidos,
    enviados: enviados ?? this.enviados,
    recebidos: recebidos ?? this.recebidos,
    etapas: [...etapas, ?etapa],
    divergencia: divergencia ?? this.divergencia,
    recebidoPor: recebidoPor ?? this.recebidoPor,
    kit: kit,
  );
}

abstract final class RegrasRequisicao {
  /// Local que guarda o material em viagem: não é de nenhum dos dois almoxarifados.
  static const localTransito = 'TRANSITO';

  /// Prazo da retirada repetida, a partir dos dias dos parâmetros.
  static Duration prazoRepeticao(int dias) => Duration(days: dias);

  static String numero(int n) => 'RQ-${n.toString().padLeft(4, '0')}';

  /// Itens que a pessoa já retirou dentro do prazo (o motivo passa a ser obrigatório).
  static Set<String> repetidos({required Iterable<RequisicaoEstoque> historico, required String pessoa, required Iterable<String> itens, required DateTime agora, int dias = 1}) => {
    if (dias > 0)
      for (final r in historico)
        if (r.pessoa == pessoa && r.tipo == TipoRequisicao.retirada && r.situacao != SituacaoRequisicao.recusada && agora.difference(r.criadaEm) < prazoRepeticao(dias))
          for (final i in r.itens)
            if (itens.contains(i.item)) i.item,
  };

  /// Itens críticos do pedido (ele espera o gestor aprovar).
  static List<String> criticos(List<ItemRequisicao> itens, List<String> criticos) => [
    for (final i in itens)
      if (criticos.contains(i.item)) i.item,
  ];

  /// Reparte o que chegou pelos lotes enviados, na ordem em que saíram.
  /// Devolve, por lote, quanto entra no destino e quanto faltou.
  static List<({LoteEnviado lote, double entra, double falta})> repartir(List<LoteEnviado> enviados, Map<String, double> recebidos) {
    final restante = {...recebidos};
    return [
      for (final l in enviados)
        () {
          final disp = restante[l.item] ?? 0;
          final entra = disp < l.quantidade ? disp : l.quantidade;
          restante[l.item] = disp - entra;
          return (lote: l, entra: entra, falta: l.quantidade - entra);
        }(),
    ];
  }
}

/// O que oferecer primeiro no balcão. Aprende com o histórico: as categorias
/// que a pessoa mais retira vêm na frente. Sem histórico, usa o setor dela
/// (cozinha → alimentícia e limpeza; preparo → tanatopraxia e EPI...).
/// A pessoa sempre pode escolher qualquer outra categoria.
abstract final class SugestoesBalcao {
  /// Ponto de partida por setor (código do cadastro → prefixos de categoria).
  static const porSetor = <String, List<String>>{
    'PRP': ['TAN', 'EPI', 'LIM'],
    'CER': ['VEL', 'ORN', 'ALI'],
    'CRM': ['CRE', 'EPI', 'LIM'],
    'FRT': ['FRO', 'LIM'],
    'OPE': ['EPI', 'LIM', 'VEL'],
    'ADM': ['ESC', 'ALI', 'LIM'],
    'COM': ['ESC', 'ALI'],
  };

  /// Quantas vezes a pessoa retirou cada item (requisições entregues ou abertas).
  static Map<String, int> itensDaPessoa(Iterable<RequisicaoEstoque> historico, String pessoa) {
    final m = <String, int>{};
    for (final r in historico) {
      if (r.pessoa != pessoa || r.tipo != TipoRequisicao.retirada || r.situacao == SituacaoRequisicao.recusada) continue;
      for (final i in r.itens) {
        m[i.item] = (m[i.item] ?? 0) + 1;
      }
    }
    return m;
  }

  /// Prefixos das categorias na ordem em que aparecem para a pessoa.
  static List<String> categorias({
    required Iterable<RequisicaoEstoque> historico,
    required String pessoa,
    required String? setor,
    required String? Function(String item) categoriaDoItem,
    required List<String> todas,
  }) {
    final peso = <String, int>{};
    itensDaPessoa(historico, pessoa).forEach((item, n) {
      final c = categoriaDoItem(item);
      if (c != null) peso[c] = (peso[c] ?? 0) + n * 10;
    });
    final doSetor = porSetor[setor] ?? const [];
    for (final (i, c) in doSetor.indexed) {
      peso[c] = (peso[c] ?? 0) + (doSetor.length - i);
    }
    final ordem = [...todas]..sort((a, b) => (peso[b] ?? 0).compareTo(peso[a] ?? 0));
    return ordem;
  }

  /// Os itens que a pessoa mais pega (para o atalho "Os que você mais pega").
  static List<String> maisPegos(Iterable<RequisicaoEstoque> historico, String pessoa, {int limite = 6}) {
    final m = itensDaPessoa(historico, pessoa).entries.toList()..sort((a, b) => b.value.compareTo(a.value));
    return [for (final e in m.take(limite)) e.key];
  }

  /// Código da pessoa no que o crachá trouxe: o link do NFC ou do QR
  /// (…/estoque/balcao?pessoa=P001), "PES:P001" ou só o número.
  static String? pessoaLida(String texto, String? Function(String) codigoDoTexto) {
    final m = RegExp(r'[?&]pessoa=([A-Za-z0-9]+)').firstMatch(texto);
    return codigoDoTexto(m?.group(1) ?? texto);
  }
}
