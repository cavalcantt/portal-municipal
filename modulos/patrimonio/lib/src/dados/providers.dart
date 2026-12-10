import 'package:cadastros/cadastros.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nucleo/nucleo.dart';

import '../dominio/bem.dart';
import 'demo_patrimonio.dart';

/// Endereço do sistema gravado no QR da plaqueta (o mesmo das placas).
const urlPlaquetas = String.fromEnvironment('URL_PLACAS', defaultValue: 'https://portal-empresas.web.app');

final bensProvider = NotifierProvider<BensNotifier, List<Bem>>(BensNotifier.new);

/// Nada se apaga do patrimônio: o bem que sai vira "baixado", com o motivo,
/// e todo o caminho dele fica no histórico.
class BensNotifier extends Notifier<List<Bem>> {
  @override
  List<Bem> build() => bensDemo(ref.read(hojeProvider));

  String get _quem => ref.read(usuarioProvider)?.nome ?? 'Sistema';

  Bem? bem(String numero) {
    for (final b in state) {
      if (b.numero == numero) return b;
    }
    return null;
  }

  Bem _achar(String numero) => bem(numero) ?? (throw StateError('Bem $numero não encontrado'));

  void _trocar(String numero, Bem Function(Bem) f) => state = [for (final b in state) b.numero == numero ? f(b) : b];

  /// Cadastra e devolve o bem com o número novo. Nasce sem plaqueta: a
  /// plaqueta é impressa e, depois de colada, o bem passa a "em uso".
  Bem cadastrar({
    required String descricao,
    required CategoriaBem categoria,
    required LugarBem lugar,
    required double valor,
    required DateTime aquisicao,
    String? marca,
    String? serie,
    String? notaFiscal,
    String? fornecedor,
    String? pedido,
    String? origemCompra,
  }) {
    if (descricao.trim().length < 3) throw ArgumentError('Descreva o bem.');
    if (valor <= 0) throw ArgumentError('Informe o valor de compra.');
    if (lugar.sala.trim().isEmpty || lugar.responsavel.trim().isEmpty) throw ArgumentError('Informe a sala e o responsável.');
    if (origemCompra != null && state.any((b) => b.origemCompra == origemCompra)) throw StateError('Esta unidade do pedido já foi cadastrada.');
    String? limpo(String? t) => (t ?? '').trim().isEmpty ? null : t!.trim();
    final b = Bem(
      numero: RegrasPatrimonio.proximoNumero(state),
      descricao: descricao.trim(),
      categoria: categoria,
      lugar: (empresa: lugar.empresa, filial: lugar.filial, sala: lugar.sala.trim(), responsavel: lugar.responsavel.trim()),
      valor: valor,
      aquisicao: aquisicao,
      marca: limpo(marca),
      serie: limpo(serie),
      notaFiscal: limpo(notaFiscal),
      fornecedor: fornecedor,
      pedido: pedido,
      origemCompra: origemCompra,
      historico: [MovimentoBem(tipo: TipoMovimentoBem.cadastro, quando: DateTime.now(), quem: _quem, texto: pedido == null ? null : 'Recebido no pedido $pedido')],
    );
    state = [...state, b];
    return b;
  }

  void colarPlaqueta(String numero) {
    final b = _achar(numero);
    if (b.situacao != SituacaoBem.semPlaqueta) return;
    _trocar(numero, (b) => b.com(MovimentoBem(tipo: TipoMovimentoBem.plaqueta, quando: DateTime.now(), quem: _quem), situacao: SituacaoBem.emUso));
  }

  void transferir(String numero, LugarBem para, {String? observacao}) {
    final b = _achar(numero);
    final erro = RegrasPatrimonio.validarTransferencia(b, para);
    if (erro != null) throw StateError(erro);
    final texto = '${b.lugar.filial} · ${b.lugar.sala} → ${para.filial} · ${para.sala}${(observacao ?? '').trim().isEmpty ? '' : ' · ${observacao!.trim()}'}';
    _trocar(numero, (b) => b.com(MovimentoBem(tipo: TipoMovimentoBem.transferencia, quando: DateTime.now(), quem: _quem, texto: texto), lugar: para));
  }

  void enviarManutencao(String numero, {required String motivo}) {
    final b = _achar(numero);
    if (!b.ativo || b.situacao == SituacaoBem.emManutencao) throw StateError('O bem não pode ir para manutenção agora.');
    if (motivo.trim().isEmpty) throw ArgumentError('Diga o defeito e quem vai consertar.');
    _trocar(numero, (b) => b.com(MovimentoBem(tipo: TipoMovimentoBem.manutencao, quando: DateTime.now(), quem: _quem, texto: motivo.trim()), situacao: SituacaoBem.emManutencao));
  }

  void voltarManutencao(String numero, {required String servico, double custo = 0}) {
    final b = _achar(numero);
    if (b.situacao != SituacaoBem.emManutencao) throw StateError('O bem não está em manutenção.');
    if (custo < 0) throw ArgumentError('Custo inválido.');
    _trocar(
      numero,
      (b) => b.com(
        MovimentoBem(tipo: TipoMovimentoBem.voltouManutencao, quando: DateTime.now(), quem: _quem, texto: servico.trim().isEmpty ? null : servico.trim(), custo: custo > 0 ? custo : null),
        situacao: SituacaoBem.emUso,
      ),
    );
  }

  void baixar(String numero, {required MotivoBaixa motivo, String? observacao}) {
    final b = _achar(numero);
    if (!b.ativo) throw StateError('O bem já está baixado.');
    final texto = '${motivo.rotulo}${(observacao ?? '').trim().isEmpty ? '' : ' · ${observacao!.trim()}'}';
    _trocar(numero, (b) => b.com(MovimentoBem(tipo: TipoMovimentoBem.baixa, quando: DateTime.now(), quem: _quem, texto: texto), situacao: SituacaoBem.baixado));
  }

  /// Inventário: o bem foi visto no lugar.
  void conferir(String numero) {
    final b = _achar(numero);
    if (!b.ativo) throw StateError('${b.numero} está baixado.');
    final agora = DateTime.now();
    _trocar(numero, (b) => b.com(MovimentoBem(tipo: TipoMovimentoBem.conferido, quando: agora, quem: _quem, texto: '${b.lugar.filial} · ${b.lugar.sala}'), conferidoEm: agora, naoEncontrado: false));
  }

  /// Inventário: procurou e não achou.
  void marcarNaoEncontrado(String numero) {
    _achar(numero);
    _trocar(numero, (b) => b.com(MovimentoBem(tipo: TipoMovimentoBem.naoEncontrado, quando: DateTime.now(), quem: _quem), naoEncontrado: true));
  }
}

/// Unidades de itens patrimoniais que o Compras recebeu e ainda não viraram
/// bem. Cada unidade vira um bem (3 cadeiras = 3 números de patrimônio).
final bensACadastrarProvider = Provider<List<BemACadastrar>>((ref) {
  final cad = ref.watch(cadastrosProvider);
  final ja = {for (final b in ref.watch(bensProvider)) ?b.origemCompra};
  return [
    for (final e in ref.watch(integracaoProvider))
      if (e is RecebimentoCompra)
        for (final i in e.itens)
          if (cad.item(i.codigo)?.categoria.patrimonial ?? false)
            for (var n = 1; n <= i.quantidade.floor(); n++)
              if (!ja.contains('${e.pedido}#${i.codigo}#$n'))
                BemACadastrar(
                  chave: '${e.pedido}#${i.codigo}#$n',
                  item: i.codigo,
                  descricao: cad.item(i.codigo)?.descricao ?? i.codigo,
                  valor: i.custoUnitario,
                  pedido: e.pedido,
                  fornecedor: e.fornecedor,
                  notaFiscal: e.notaFiscal,
                  chegouEm: e.quando,
                ),
  ];
});
