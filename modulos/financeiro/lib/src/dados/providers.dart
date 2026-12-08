import 'package:cadastros/cadastros.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nucleo/nucleo.dart';

import '../dominio/financas.dart';
import 'demo_financeiro.dart';

/// Contas lançadas à mão (e as da demonstração).
final contasManuaisProvider = NotifierProvider<ContasManuaisNotifier, List<Conta>>(ContasManuaisNotifier.new);

class ContasManuaisNotifier extends Notifier<List<Conta>> {
  @override
  List<Conta> build() => contasDemo(ref.read(hojeProvider));

  void adicionar(Conta c) => state = [...state, c];
}

/// Baixas feitas nesta sessão: código da conta → quando foi paga/recebida.
final baixasProvider = NotifierProvider<BaixasNotifier, Map<String, DateTime>>(BaixasNotifier.new);

class BaixasNotifier extends Notifier<Map<String, DateTime>> {
  @override
  Map<String, DateTime> build() => const {};

  void baixar(String codigo) => state = {...state, codigo: DateTime.now()};
}

/// Todas as contas: as manuais, as que vieram de Compras (cada nota recebida
/// vira conta a pagar) e a folha do mês (vinda do RH), com as baixas aplicadas.
final contasProvider = Provider<List<Conta>>((ref) {
  final hoje = ref.watch(hojeProvider);
  final cad = ref.watch(cadastrosProvider);
  final baixas = ref.watch(baixasProvider);
  final folha = ref.watch(resumoFolhaProvider);
  final todas = <Conta>[
    ...ref.watch(contasManuaisProvider),
    for (final e in ref.watch(integracaoProvider))
      if (e is RecebimentoCompra)
        Conta(
          codigo: 'CP-${e.pedido}',
          categoria: CategoriaFinanceira.fornecedores,
          descricao: 'Boleto da ${e.notaFiscal} · ${e.pedido}',
          contraparte: cad.fornecedor(e.fornecedor)?.nomeFantasia ?? e.fornecedor,
          vencimento: e.vencimento,
          valor: e.total,
          documento: e.notaFiscal,
          origem: 'Compras (automático)',
        ),
    if (folha != null)
      Conta(
        codigo: 'CP-FOLHA',
        categoria: CategoriaFinanceira.folha,
        descricao: 'Salários de ${folha.pessoas} colaboradores',
        contraparte: 'Folha do mês',
        vencimento: DateTime(hoje.year, hoje.month + 1, 5),
        valor: folha.liquido,
        origem: 'RH (automático)',
      ),
  ];
  return [for (final c in todas) baixas.containsKey(c.codigo) && c.pagaEm == null ? c.baixar(baixas[c.codigo]!) : c];
});

/// Saldo de hoje: o das contas bancárias mais o que foi baixado na sessão.
final saldoProvider = Provider<double>((ref) {
  final contas = ref.watch(contasProvider);
  final baixas = ref.watch(baixasProvider);
  var s = contasBancariasDemo.fold(0.0, (t, c) => t + c.saldo);
  for (final c in contas) {
    if (!baixas.containsKey(c.codigo)) continue;
    s += c.tipo == TipoConta.receber ? c.valor : -c.valor;
  }
  return s;
});

/// Recebimento médio por dia das mensalidades (carteira × adimplência).
final recorrenteDiarioProvider = Provider<double>(
  (ref) => carteiraPlanosDemo.contratos * carteiraPlanosDemo.mensalidadeMedia * carteiraPlanosDemo.adimplencia / 30,
);

final fluxoProvider = Provider<List<DiaFluxo>>(
  (ref) => projetarFluxo(
    saldoInicial: ref.watch(saldoProvider),
    contas: ref.watch(contasProvider),
    hoje: ref.watch(hojeProvider),
    recebimentoRecorrentePorDia: ref.watch(recorrenteDiarioProvider),
  ),
);

final parcelasAtrasadasProvider = Provider<List<ParcelaAtrasada>>((ref) => parcelasAtrasadasDemo(ref.watch(hojeProvider)));

/// Contratos já avisados da cobrança nesta sessão.
final cobradosProvider = NotifierProvider<CobradosNotifier, Set<String>>(CobradosNotifier.new);

class CobradosNotifier extends Notifier<Set<String>> {
  @override
  Set<String> build() => const {};

  void marcar(Iterable<String> contratos) => state = {...state, ...contratos};
}
