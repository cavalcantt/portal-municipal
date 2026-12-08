import '../dominio/compras.dart';

/// Dados de demonstração de Compras. Os pedidos em aberto batem com o que o
/// estoque mostra (urna sextavada, fluido de cavidade e copos esperando entrega).
List<PedidoCompra> pedidosDemo(DateTime hoje) {
  final d = DateTime(hoje.year, hoje.month, hoje.day);
  DateTime dia(int n) => d.add(Duration(days: n, hours: 10));
  return [
    PedidoCompra(
      codigo: 'PC-0419',
      fornecedor: 'F007',
      linhas: const [(item: '21', quantidade: 60, preco: 9.45), (item: '20', quantidade: 30, preco: 21.1)],
      emissao: dia(-1),
      previsao: dia(0),
      etapa: EtapaPedido.aprovado,
      aprovadoPor: 'Patrícia Gomes',
    ),
    PedidoCompra(
      codigo: 'PC-0418',
      fornecedor: 'F003',
      linhas: const [(item: '8', quantidade: 20, preco: 52.9), (item: '12', quantidade: 6, preco: 139)],
      emissao: dia(-3),
      previsao: dia(1),
      etapa: EtapaPedido.enviado,
      aprovadoPor: 'Patrícia Gomes',
      cotacao: 'COT-029',
    ),
    PedidoCompra(
      codigo: 'PC-0417',
      fornecedor: 'F001',
      linhas: const [(item: '1', quantidade: 5, preco: 2790), (item: '3', quantidade: 4, preco: 1455)],
      emissao: dia(-8),
      previsao: dia(-2),
      etapa: EtapaPedido.enviado,
      aprovadoPor: 'Guilherme Cardassi',
      cotacao: 'COT-028',
    ),
    PedidoCompra(
      codigo: 'PC-0416',
      fornecedor: 'F004',
      linhas: const [(item: '29', quantidade: 200, preco: 3.05), (item: '30', quantidade: 120, preco: 6.2), (item: '13', quantidade: 20, preco: 40.5)],
      emissao: dia(-1),
      previsao: dia(1),
      aprovadoPor: null,
    ),
    for (var i = 0; i < 14; i++)
      PedidoCompra(
        codigo: 'PC-${(402 + i).toString().padLeft(4, '0')}',
        fornecedor: const ['F001', 'F004', 'F005', 'F007', 'F002', 'F003', 'F006'][i % 7],
        linhas: [
          [(item: '2', quantidade: 12.0, preco: 680.0), (item: '6', quantidade: 6.0, preco: 600.0)],
          [(item: '28', quantidade: 10.0, preco: 38.9), (item: '33', quantidade: 4.0, preco: 70.0)],
          [(item: '15', quantidade: 20.0, preco: 138.0), (item: '14', quantidade: 4.0, preco: 315.0)],
          [(item: '20', quantidade: 40.0, preco: 21.3), (item: '22', quantidade: 20.0, preco: 5.3)],
          [(item: '25', quantidade: 10.0, preco: 160.0), (item: '4', quantidade: 3.0, preco: 510.0)],
          [(item: '7', quantidade: 25.0, preco: 94.0)],
          [(item: '16', quantidade: 30.0, preco: 37.0), (item: '19', quantidade: 30.0, preco: 28.5)],
        ][i % 7],
        emissao: dia(-58 + i * 4),
        previsao: dia(-54 + i * 4),
        etapa: EtapaPedido.recebido,
        recebidoEm: dia(-54 + i * 4 + (i % 4 == 0 ? 2 : 0)),
        notaFiscal: 'NF ${18100 + i * 7}',
        aprovadoPor: i.isEven ? 'Patrícia Gomes' : 'Guilherme Cardassi',
      ),
  ];
}

List<Requisicao> requisicoesDemo(DateTime hoje) {
  final d = DateTime(hoje.year, hoje.month, hoje.day);
  return [
    Requisicao(
      codigo: 'RQ-0317',
      setor: 'CER',
      solicitante: 'Marta Ribeiro',
      data: d.add(const Duration(hours: 8)),
      itens: const [(item: '23', quantidade: 40), (item: '24', quantidade: 6)],
      justificativa: 'Finados e missas de 7º dia da semana',
    ),
    Requisicao(
      codigo: 'RQ-0316',
      setor: 'FRT',
      solicitante: 'Antônio Faria',
      data: d.subtract(const Duration(days: 1, hours: -9)),
      itens: const [(item: '35', quantidade: 12), (item: '36', quantidade: 6)],
      urgente: true,
      justificativa: 'Revisão do carro 3 na sexta',
    ),
    Requisicao(
      codigo: 'RQ-0315',
      setor: 'PRP',
      solicitante: 'Juliana Prado',
      data: d.subtract(const Duration(days: 2)),
      itens: const [(item: '31', quantidade: 6)],
      situacao: SituacaoRequisicao.emCotacao,
    ),
  ];
}

List<Cotacao> cotacoesDemo(DateTime hoje) {
  final d = DateTime(hoje.year, hoje.month, hoje.day);
  return [
    Cotacao(
      codigo: 'COT-030',
      data: d.subtract(const Duration(days: 1)),
      requisicoes: const ['RQ-0315'],
      itens: const [(item: '31', quantidade: 6), (item: '28', quantidade: 12), (item: '32', quantidade: 8)],
      propostas: const [
        Proposta(fornecedor: 'F004', prazoDias: 2, precos: {'31': 13.5, '28': 38.9, '32': 47.2}),
        Proposta(fornecedor: 'F007', prazoDias: 1, frete: 25, precos: {'32': 44.9}),
        Proposta(fornecedor: 'F003', prazoDias: 4, precos: {'31': 15.9, '28': 36.4}),
      ],
    ),
    Cotacao(
      codigo: 'COT-029',
      data: d.subtract(const Duration(days: 4)),
      fechada: true,
      itens: const [(item: '8', quantidade: 20), (item: '12', quantidade: 6)],
      propostas: const [
        Proposta(fornecedor: 'F003', prazoDias: 4, precos: {'8': 52.9, '12': 139}),
        Proposta(fornecedor: 'F004', prazoDias: 2, precos: {'8': 57.5, '12': 151}),
      ],
    ),
  ];
}
