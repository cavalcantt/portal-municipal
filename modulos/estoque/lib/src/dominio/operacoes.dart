import 'package:cadastros/cadastros.dart';

import 'motor.dart';
import 'movimento.dart';

/// Monta os movimentos de cada operação já conferindo as regras: saldo nunca
/// negativo, saída pelo lote que vence primeiro, lote vencido não sai,
/// ajuste e descarte sempre com justificativa.
class OperacoesEstoque {
  OperacoesEstoque(this.motor, {required this.quem, required this.agora, required this.novoId});

  final MotorEstoque motor;
  final String quem;
  final DateTime agora;
  final String Function() novoId;

  ItemCadastro _item(String codigo) {
    final i = motor.cadastros.item(codigo);
    if (i == null) throw ArgumentError('Item $codigo não está cadastrado');
    return i;
  }

  /// Entrada (compra, doação, devolução). Item com lote e validade exige os
  /// dois; urna (número de série) gera um registro por unidade.
  List<Movimento> entrada({
    required String item,
    required String local,
    required double quantidade,
    required double custoUnitario,
    String? lote,
    DateTime? validade,
    String? documento,
    String? motivo,
  }) {
    final cad = _item(item);
    if (quantidade <= 0) throw ArgumentError('A quantidade precisa ser maior que zero');
    if (cad.controle == ControleItem.loteValidade && (lote == null || lote.isEmpty || validade == null)) {
      throw ArgumentError('${cad.descricao} precisa de lote e validade');
    }
    if (cad.controle == ControleItem.serie) {
      if (quantidade != quantidade.roundToDouble()) throw ArgumentError('Item com número de série entra em unidades inteiras');
      final base = lote ?? '${cad.codigo}-${agora.millisecondsSinceEpoch % 100000}';
      return [
        for (var n = 1; n <= quantidade; n++)
          Movimento(
            id: novoId(),
            tipo: TipoMovimento.entrada,
            item: item,
            quantidade: 1,
            quando: agora,
            quem: quem,
            destino: local,
            lote: '$base-${n.toString().padLeft(2, '0')}',
            custoUnitario: custoUnitario,
            documento: documento,
            motivo: motivo ?? 'Compra',
          ),
      ];
    }
    return [
      Movimento(
        id: novoId(),
        tipo: TipoMovimento.entrada,
        item: item,
        quantidade: quantidade,
        quando: agora,
        quem: quem,
        destino: local,
        lote: lote,
        validade: validade,
        custoUnitario: custoUnitario,
        documento: documento,
        motivo: motivo ?? 'Compra',
      ),
    ];
  }

  /// Saída para um setor ou para um serviço. Escolhe os lotes sozinho.
  List<Movimento> saida({required String item, required String local, required double quantidade, String? setor, String? documento, String? motivo, TipoMovimento tipo = TipoMovimento.saida}) {
    _item(item);
    if (quantidade <= 0) throw ArgumentError('A quantidade precisa ser maior que zero');
    final retiradas = motor.escolherLotes(item, local, quantidade, hoje: agora);
    return [
      for (final r in retiradas)
        Movimento(
          id: novoId(),
          tipo: tipo,
          item: item,
          quantidade: r.quantidade,
          quando: agora,
          quem: quem,
          origem: local,
          lote: r.lote,
          validade: r.validade,
          setor: setor,
          documento: documento,
          motivo: motivo,
        ),
    ];
  }

  /// Transferência entre locais (ex.: almoxarifado para a sala de preparo).
  List<Movimento> transferencia({required String item, required String origem, required String destino, required double quantidade, String? motivo}) {
    if (origem == destino) throw ArgumentError('Origem e destino são o mesmo local');
    final retiradas = motor.escolherLotes(item, origem, quantidade, hoje: agora);
    return [
      for (final r in retiradas)
        Movimento(
          id: novoId(),
          tipo: TipoMovimento.transferencia,
          item: item,
          quantidade: r.quantidade,
          quando: agora,
          quem: quem,
          origem: origem,
          destino: destino,
          lote: r.lote,
          validade: r.validade,
          motivo: motivo,
        ),
    ];
  }

  /// Ajuste depois da contagem: a diferença entre o contado e o sistema.
  Movimento ajuste({required String item, required String local, required double diferenca, required String justificativa, String? lote}) {
    if (justificativa.trim().length < 5) throw ArgumentError('Explique o motivo do ajuste');
    if (diferenca < 0 && motor.saldoItem(item, local: local) + diferenca < -1e-9) {
      throw SaldoInsuficiente(item, -diferenca, motor.saldoItem(item, local: local));
    }
    return Movimento(id: novoId(), tipo: TipoMovimento.ajuste, item: item, quantidade: diferenca, quando: agora, quem: quem, destino: local, lote: lote, motivo: justificativa.trim());
  }

  /// Descarte de um lote (vencido, avariado).
  Movimento descarte({required String item, required String local, required String lote, required String motivo}) {
    Saldo? s;
    for (final x in motor.saldos) {
      if (x.item == item && x.local == local && x.lote == lote) s = x;
    }
    if (s == null) throw ArgumentError('Lote $lote não tem saldo em $local');
    return Movimento(id: novoId(), tipo: TipoMovimento.descarte, item: item, quantidade: s.quantidade, quando: agora, quem: quem, origem: local, lote: lote, validade: s.validade, motivo: motivo);
  }
}
