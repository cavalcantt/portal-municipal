import 'package:flutter/foundation.dart';

/// Um item de um evento de integração (código do cadastro, quantidade e custo).
@immutable
class ItemEvento {
  const ItemEvento({required this.codigo, required this.quantidade, required this.custoUnitario, this.lote, this.validade});
  final String codigo;
  final double quantidade;
  final double custoUnitario;
  final String? lote;
  final DateTime? validade;

  double get total => quantidade * custoUnitario;
}

/// Algo que um módulo fez e que outro módulo precisa saber. Um módulo nunca
/// chama outro: ele publica o evento aqui e quem precisa lê.
@immutable
sealed class EventoIntegracao {
  const EventoIntegracao({required this.quando, required this.quem});
  final DateTime quando;
  final String quem;
}

/// Compras recebeu um pedido: o Estoque dá a entrada e o Financeiro lança a conta.
class RecebimentoCompra extends EventoIntegracao {
  const RecebimentoCompra({
    required super.quando,
    required super.quem,
    required this.pedido,
    required this.fornecedor,
    required this.localDestino,
    required this.itens,
    required this.notaFiscal,
    required this.vencimento,
  });

  final String pedido;
  final String fornecedor;
  final String localDestino;
  final List<ItemEvento> itens;
  final String notaFiscal;

  /// Vencimento do boleto da nota, para o contas a pagar.
  final DateTime vencimento;

  double get total => itens.fold(0, (s, i) => s + i.total);
}

/// O Estoque deu baixa de material num serviço: o Financeiro sabe o custo dele.
class ConsumoServico extends EventoIntegracao {
  const ConsumoServico({required super.quando, required super.quem, required this.servico, required this.plano, required this.custoTotal});

  final String servico;
  final String plano;
  final double custoTotal;
}

/// Quem está no galpão pediu material para o time de compras: o que falta,
/// quanto e por quê. Compras recebe como requisição aberta.
class SolicitacaoCompra extends EventoIntegracao {
  const SolicitacaoCompra({required super.quando, required super.quem, required this.setor, required this.itens, this.motivo, this.urgente = false});

  /// Setor ou centro de custo de quem pediu.
  final String setor;
  final List<ItemEvento> itens;
  final String? motivo;
  final bool urgente;
}

/// O que o estoque precisa comprar (abaixo do mínimo ou acabando). Quem
/// calcula é o Estoque; Compras só lê, pelo [necessidadesCompraProvider].
@immutable
class NecessidadeCompra {
  const NecessidadeCompra({required this.item, required this.quantidade, required this.saldo, required this.minimo, required this.motivo});
  final String item;
  final double quantidade;
  final double saldo;
  final double minimo;
  final String motivo;
}

/// Resumo dos serviços de um plano no mês (vem do Estoque: quantos, quanto
/// valem e quanto custou o material). O Financeiro usa no resultado.
@immutable
class ResumoServico {
  const ResumoServico({required this.plano, required this.quantidade, required this.receita, required this.custoMaterial});
  final String plano;
  final int quantidade;
  final double receita;
  final double custoMaterial;
}

/// Total da folha do mês (vem do RH), para o contas a pagar.
@immutable
class ResumoFolha {
  const ResumoFolha({required this.liquido, required this.fgts, required this.pessoas});
  final double liquido;
  final double fgts;
  final int pessoas;
}

enum TipoNotificacao { abaixoMinimo, acabou, chegou, vencendo, informacao }

/// Aviso para um time (ex.: Compras recebe "item abaixo do mínimo"). Quem
/// recebe é definido pelo módulo de destino: vê quem pode abrir aquele módulo.
@immutable
class Notificacao {
  const Notificacao({required this.id, required this.tipo, required this.titulo, required this.texto, required this.quando, required this.paraModulo, this.rota, this.lida = false});

  final String id;
  final TipoNotificacao tipo;
  final String titulo;
  final String texto;
  final DateTime quando;

  /// Nome do módulo que recebe (o `name` do ModuloId: compras, almoxarifado).
  final String paraModulo;

  /// Tela que resolve o aviso.
  final String? rota;
  final bool lida;

  Notificacao lidaAgora() => Notificacao(id: id, tipo: tipo, titulo: titulo, texto: texto, quando: quando, paraModulo: paraModulo, rota: rota, lida: true);
}
