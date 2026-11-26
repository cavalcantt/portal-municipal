import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nucleo/nucleo.dart';

import '../dominio/modelos.dart';
import '../dominio/rede.dart';
import 'demo.dart';

/// A rede da cidade. Hoje vem da demonstração; com o banco, este provider
/// passa a ler do Supabase do município e nenhuma tela muda.
final redeProvider = Provider<RedeEducacao>((ref) => redeDemonstracao(ref.watch(hojeProvider)));

/// Fila de pedidos de vaga (creche e pré-escola).
final filaVagasProvider = NotifierProvider<FilaVagasNotifier, List<PedidoVaga>>(FilaVagasNotifier.new);

class FilaVagasNotifier extends Notifier<List<PedidoVaga>> {
  @override
  List<PedidoVaga> build() => filaDemonstracao(ref.watch(hojeProvider));

  /// Roda a matrícula automática e devolve quantos pedidos ganharam vaga.
  int encaixar() {
    final antes = state.where((p) => p.situacao == SituacaoPedido.encaixado).length;
    state = encaixarAutomaticamente(ref.read(redeProvider), state);
    return state.where((p) => p.situacao == SituacaoPedido.encaixado).length - antes;
  }

  /// Novo pedido de vaga (feito na Secretaria ou vindo do app da família).
  void adicionar(PedidoVaga p) => state = [...state, p];

  /// Confirma a matrícula de um pedido que já tem vaga.
  void matricular(String id) => state = [
    for (final p in state) p.id == id ? p.copyWith(situacao: SituacaoPedido.matriculado) : p,
  ];
}
