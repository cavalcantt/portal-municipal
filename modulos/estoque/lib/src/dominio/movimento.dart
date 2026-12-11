import 'package:flutter/material.dart';

enum TipoMovimento {
  entrada('Entrada', Icons.south_west_rounded),
  saida('Saída', Icons.north_east_rounded),
  consumoServico('Baixa de serviço', Icons.assignment_turned_in_outlined),
  transferencia('Transferência', Icons.swap_horiz_rounded),
  ajuste('Ajuste de inventário', Icons.tune_rounded),
  descarte('Descarte', Icons.delete_outline_rounded);

  const TipoMovimento(this.rotulo, this.icone);
  final String rotulo;
  final IconData icone;

  /// Tira do saldo (saída, baixa de serviço e descarte).
  bool get consome => this == saida || this == consumoServico || this == descarte;
}

/// Um movimento de estoque. Nada se apaga: para corrigir, faz-se um ajuste
/// com justificativa. Todo movimento diz quem, quando, de onde, para onde e por quê.
@immutable
class Movimento {
  const Movimento({
    required this.id,
    required this.tipo,
    required this.item,
    required this.quantidade,
    required this.quando,
    required this.quem,
    this.origem,
    this.destino,
    this.lote,
    this.validade,
    this.custoUnitario,
    this.documento,
    this.motivo,
    this.setor,
    this.empresa,
  });

  final String id;
  final TipoMovimento tipo;

  /// Código do item no cadastro.
  final String item;

  /// Sempre positiva, menos no ajuste (negativa quando faltou na contagem).
  final double quantidade;
  final DateTime quando;
  final String quem;

  /// Local de onde sai (saída, baixa, transferência, descarte).
  final String? origem;

  /// Local onde entra (entrada, transferência, ajuste).
  final String? destino;

  /// Lote (ou número de série, nas urnas).
  final String? lote;
  final DateTime? validade;

  /// Custo da entrada (as saídas usam o custo médio).
  final double? custoUnitario;

  /// Nota fiscal, pedido de compra ou número do atendimento.
  final String? documento;
  final String? motivo;
  final String? setor;

  /// Empresa (CNPJ) do grupo que consumiu (código do cadastro).
  final String? empresa;
}
