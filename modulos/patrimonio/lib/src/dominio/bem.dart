import 'package:flutter/material.dart';

/// Grupo do bem. A vida útil serve para a depreciação (valor de hoje).
enum CategoriaBem {
  mobiliario('Mobiliário', Icons.chair_outlined, 10),
  climatizacao('Climatização e eletro', Icons.ac_unit_rounded, 10),
  informatica('Informática', Icons.computer_outlined, 5),
  medico('Equipamento médico e odontológico', Icons.medical_services_outlined, 10),
  equipamento('Máquinas e equipamentos', Icons.precision_manufacturing_outlined, 10),
  veiculo('Veículos', Icons.directions_car_outlined, 5),
  outro('Outros', Icons.category_outlined, 10);

  const CategoriaBem(this.rotulo, this.icone, this.vidaUtilAnos);
  final String rotulo;
  final IconData icone;
  final int vidaUtilAnos;
}

enum SituacaoBem {
  semPlaqueta('Sem plaqueta'),
  emUso('Em uso'),
  emManutencao('Em manutenção'),
  baixado('Baixado');

  const SituacaoBem(this.rotulo);
  final String rotulo;
}

enum MotivoBaixa {
  quebra('Quebrou sem conserto'),
  obsoleto('Obsoleto ou sem uso'),
  venda('Vendido'),
  doacao('Doado'),
  furto('Furto ou perda');

  const MotivoBaixa(this.rotulo);
  final String rotulo;
}

enum TipoMovimentoBem {
  cadastro('Cadastrado', Icons.add_circle_outline_rounded),
  plaqueta('Plaqueta colada', Icons.qr_code_2_rounded),
  transferencia('Transferido', Icons.swap_horiz_rounded),
  manutencao('Foi para manutenção', Icons.build_outlined),
  voltouManutencao('Voltou da manutenção', Icons.task_alt_rounded),
  conferido('Conferido no inventário', Icons.fact_check_outlined),
  naoEncontrado('Não encontrado no inventário', Icons.search_off_rounded),
  baixa('Baixa', Icons.remove_circle_outline_rounded);

  const TipoMovimentoBem(this.rotulo, this.icone);
  final String rotulo;
  final IconData icone;
}

/// O que aconteceu com o bem, quando e quem fez.
@immutable
class MovimentoBem {
  const MovimentoBem({required this.tipo, required this.quando, required this.quem, this.texto, this.custo});
  final TipoMovimentoBem tipo;
  final DateTime quando;
  final String quem;
  final String? texto;

  /// Custo da manutenção, quando houver.
  final double? custo;
}

/// Onde o bem está: empresa (CNPJ), filial e sala, com quem responde por ele.
typedef LugarBem = ({String empresa, String filial, String sala, String responsavel});

/// Um bem do patrimônio. O [numero] (PAT-000123) vai na plaqueta com QR.
@immutable
class Bem {
  const Bem({
    required this.numero,
    required this.descricao,
    required this.categoria,
    required this.lugar,
    required this.valor,
    required this.aquisicao,
    this.situacao = SituacaoBem.semPlaqueta,
    this.marca,
    this.serie,
    this.notaFiscal,
    this.fornecedor,
    this.pedido,
    this.origemCompra,
    this.historico = const [],
    this.conferidoEm,
    this.naoEncontrado = false,
  });

  final String numero;
  final String descricao;
  final CategoriaBem categoria;
  final LugarBem lugar;

  /// Valor de compra.
  final double valor;
  final DateTime aquisicao;
  final SituacaoBem situacao;

  /// Marca e modelo.
  final String? marca;

  /// Número de série do fabricante.
  final String? serie;
  final String? notaFiscal;

  /// Código do fornecedor no cadastro.
  final String? fornecedor;

  /// Pedido de compra que trouxe o bem.
  final String? pedido;

  /// Chave da unidade recebida pelo Compras (pedido#item#n), para não
  /// cadastrar a mesma unidade duas vezes.
  final String? origemCompra;
  final List<MovimentoBem> historico;
  final DateTime? conferidoEm;

  /// O último inventário não achou o bem.
  final bool naoEncontrado;

  bool get ativo => situacao != SituacaoBem.baixado;

  /// Valor de hoje: perde o valor em linha reta ao longo da vida útil.
  double valorAtual(DateTime hoje) {
    final meses = (hoje.year - aquisicao.year) * 12 + hoje.month - aquisicao.month;
    final vida = categoria.vidaUtilAnos * 12;
    if (meses <= 0) return valor;
    if (meses >= vida) return 0;
    return valor * (1 - meses / vida);
  }

  /// Sem conferência no último ano (ou nunca conferido).
  bool precisaConferir(DateTime hoje) => ativo && (conferidoEm == null || hoje.difference(conferidoEm!).inDays > RegrasPatrimonio.diasEntreInventarios);

  Bem copyWith({LugarBem? lugar, SituacaoBem? situacao, List<MovimentoBem>? historico, DateTime? conferidoEm, bool? naoEncontrado}) => Bem(
    numero: numero,
    descricao: descricao,
    categoria: categoria,
    lugar: lugar ?? this.lugar,
    valor: valor,
    aquisicao: aquisicao,
    situacao: situacao ?? this.situacao,
    marca: marca,
    serie: serie,
    notaFiscal: notaFiscal,
    fornecedor: fornecedor,
    pedido: pedido,
    origemCompra: origemCompra,
    historico: historico ?? this.historico,
    conferidoEm: conferidoEm ?? this.conferidoEm,
    naoEncontrado: naoEncontrado ?? this.naoEncontrado,
  );

  /// Novo movimento no fim do histórico.
  Bem com(MovimentoBem m, {LugarBem? lugar, SituacaoBem? situacao, DateTime? conferidoEm, bool? naoEncontrado}) =>
      copyWith(lugar: lugar, situacao: situacao, historico: [...historico, m], conferidoEm: conferidoEm, naoEncontrado: naoEncontrado);
}

/// Uma unidade que o Compras recebeu de um item patrimonial e que ainda não
/// virou bem (falta o número, a sala e o responsável).
@immutable
class BemACadastrar {
  const BemACadastrar({required this.chave, required this.item, required this.descricao, required this.valor, required this.pedido, required this.fornecedor, required this.notaFiscal, required this.chegouEm});
  final String chave;
  final String item;
  final String descricao;
  final double valor;
  final String pedido;
  final String fornecedor;
  final String notaFiscal;
  final DateTime chegouEm;
}

abstract final class RegrasPatrimonio {
  static const diasEntreInventarios = 365;

  static String numero(int n) => 'PAT-${n.toString().padLeft(6, '0')}';

  /// Próximo número livre (nunca reaproveita o de um bem baixado).
  static String proximoNumero(Iterable<Bem> bens) {
    var maior = 0;
    for (final b in bens) {
      final n = int.tryParse(b.numero.replaceAll(RegExp(r'\D'), '')) ?? 0;
      if (n > maior) maior = n;
    }
    return numero(maior + 1);
  }

  /// Acha o número em qualquer coisa lida ou digitada: o link do QR
  /// (…/patrimonio/bem?n=PAT-000012), "PAT-12", "pat 000012" ou só "12".
  static String? numeroDoTexto(String texto) {
    final t = texto.trim().toUpperCase();
    final m = RegExp(r'PAT[\s-]*(\d+)').firstMatch(t) ?? RegExp(r'^(\d+)$').firstMatch(t);
    if (m == null) return null;
    final n = int.tryParse(m.group(1)!);
    return n == null || n == 0 ? null : numero(n);
  }

  /// Link gravado no QR da plaqueta: abre a ficha do bem no celular.
  static String link(String base, String numero) => '${base.endsWith('/') ? base.substring(0, base.length - 1) : base}/patrimonio/bem?n=$numero';

  /// Transferir exige destino diferente e responsável.
  static String? validarTransferencia(Bem b, LugarBem para) {
    if (!b.ativo) return 'Bem baixado não pode ser transferido.';
    if (b.situacao == SituacaoBem.emManutencao) return 'O bem está em manutenção. Registre a volta antes de transferir.';
    if (para.responsavel.trim().isEmpty) return 'Informe quem responde pelo bem no destino.';
    if (para.sala.trim().isEmpty) return 'Informe a sala ou o setor de destino.';
    if (para.empresa == b.lugar.empresa && para.filial == b.lugar.filial && para.sala.trim() == b.lugar.sala) return 'O destino é o mesmo lugar de hoje.';
    return null;
  }
}
