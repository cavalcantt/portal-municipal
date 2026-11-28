import 'package:flutter/foundation.dart';

/// Como o estoque funciona nesta organização. Os nomes que aparecem nas
/// telas saem daqui: a funerária chama de "Atendimento" e "Kit do plano"; a
/// prefeitura pode chamar de "Pedido da escola" e "Kit escolar".
@immutable
class ConfiguracaoEstoque {
  const ConfiguracaoEstoque({
    this.usaServicos = true,
    this.servico = 'Atendimento',
    this.servicos = 'Atendimentos',
    this.kit = 'Kit do plano',
    this.kits = 'Kits por plano',
    this.localPadrao = 'ALM',
    this.diasAlertaValidade = 30,
    this.diasSemGiro = 45,
    this.contagemCega = true,
    this.conferirAposSaida = true,
    this.motivosSaida = const ['Uso do setor', 'Reposição de sala', 'Doação', 'Empréstimo'],
    this.motivosAjuste = const ['Diferença na contagem', 'Erro de lançamento', 'Avaria', 'Extravio'],
    this.motivosDescarte = const ['Vencido', 'Avariado', 'Contaminado'],
    this.regraVolumes = const RegraVolumes(),
  });

  /// Liga a baixa por serviço (kit). Quem só controla almoxarifado desliga.
  final bool usaServicos;
  final String servico;
  final String servicos;
  final String kit;
  final String kits;

  /// Local de onde sai a baixa dos kits.
  final String localPadrao;
  final int diasAlertaValidade;
  final int diasSemGiro;

  /// No inventário, quem conta não vê o saldo do sistema.
  final bool contagemCega;

  /// Depois de uma saída pela placa, pergunta quantos ficaram (contagem
  /// cíclica: o estoque vai sendo conferido sem parar para inventário).
  final bool conferirAposSaida;
  final List<String> motivosSaida;
  final List<String> motivosAjuste;
  final List<String> motivosDescarte;

  /// Quantos volumes o mapa mostra em cada faixa de saldo.
  final RegraVolumes regraVolumes;

  ConfiguracaoEstoque copyWith({
    bool? usaServicos,
    String? servico,
    String? servicos,
    String? kit,
    String? kits,
    String? localPadrao,
    int? diasAlertaValidade,
    int? diasSemGiro,
    bool? contagemCega,
    bool? conferirAposSaida,
    List<String>? motivosSaida,
    List<String>? motivosAjuste,
    List<String>? motivosDescarte,
    RegraVolumes? regraVolumes,
  }) => ConfiguracaoEstoque(
    usaServicos: usaServicos ?? this.usaServicos,
    servico: servico ?? this.servico,
    servicos: servicos ?? this.servicos,
    kit: kit ?? this.kit,
    kits: kits ?? this.kits,
    localPadrao: localPadrao ?? this.localPadrao,
    diasAlertaValidade: diasAlertaValidade ?? this.diasAlertaValidade,
    diasSemGiro: diasSemGiro ?? this.diasSemGiro,
    contagemCega: contagemCega ?? this.contagemCega,
    conferirAposSaida: conferirAposSaida ?? this.conferirAposSaida,
    motivosSaida: motivosSaida ?? this.motivosSaida,
    motivosAjuste: motivosAjuste ?? this.motivosAjuste,
    motivosDescarte: motivosDescarte ?? this.motivosDescarte,
    regraVolumes: regraVolumes ?? this.regraVolumes,
  );
}

/// A regra das prateleiras do mapa (o padrão visual de volumes):
/// - 5 volumes (tudo certo): saldo a partir de [cheioPctMaximo]% do máximo;
/// - 3 (diminuindo): do mínimo até antes do "tudo certo";
/// - 2 (atenção): abaixo do mínimo, mas a partir de [atencaoPctMinimo]% dele;
/// - 1 (acabando): abaixo disso, com algum saldo;
/// - vazia (acabou): saldo zero.
/// Item sem máximo usa o dobro do mínimo como teto.
@immutable
class RegraVolumes {
  const RegraVolumes({this.cheioPctMaximo = 60, this.atencaoPctMinimo = 50});
  final int cheioPctMaximo;
  final int atencaoPctMinimo;

  /// Onde começa cada faixa para um item.
  ({double cheio, double minimo, double atencao}) limites(double minimo, double maximo) {
    final teto = maximo > 0 ? maximo : minimo * 2;
    final cheio = teto * cheioPctMaximo / 100;
    return (cheio: cheio < minimo ? minimo : cheio, minimo: minimo, atencao: minimo * atencaoPctMinimo / 100);
  }

  RegraVolumes copyWith({int? cheioPctMaximo, int? atencaoPctMinimo}) =>
      RegraVolumes(cheioPctMaximo: cheioPctMaximo ?? this.cheioPctMaximo, atencaoPctMinimo: atencaoPctMinimo ?? this.atencaoPctMinimo);
}
