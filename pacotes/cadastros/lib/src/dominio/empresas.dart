import 'package:flutter/foundation.dart';

/// Ramo de uma empresa do grupo. Muda pouco: serve para filtrar e para os
/// relatórios de consumo e de patrimônio por ramo.
enum RamoEmpresa {
  funeraria('Funerária'),
  crematorio('Crematório'),
  clinica('Clínica de especialidades'),
  odontologia('Clínica odontológica'),
  planos('Planos de assistência'),
  administracao('Administração'),
  outro('Outro');

  const RamoEmpresa(this.rotulo);
  final String rotulo;
}

/// Uma empresa (CNPJ) do grupo. Todo consumo, compra e bem do patrimônio diz
/// de qual empresa é, para saber quanto cada uma gastou e o que cada uma tem.
/// [pontoApoio] é a filial que atende a empresa (onde fica o estoque dela).
@immutable
class EmpresaGrupo {
  const EmpresaGrupo({required this.codigo, required this.nome, required this.cnpj, required this.ramo, required this.pontoApoio, this.ativo = true});

  final String codigo;
  final String nome;
  final String cnpj;
  final RamoEmpresa ramo;
  final String pontoApoio;
  final bool ativo;

  String get rotulo => '$nome · $cnpj';

  EmpresaGrupo copyWith({String? nome, String? cnpj, RamoEmpresa? ramo, String? pontoApoio, bool? ativo}) =>
      EmpresaGrupo(codigo: codigo, nome: nome ?? this.nome, cnpj: cnpj ?? this.cnpj, ramo: ramo ?? this.ramo, pontoApoio: pontoApoio ?? this.pontoApoio, ativo: ativo ?? this.ativo);
}

/// Pontos de apoio (filiais) e empresas do grupo.
@immutable
class GrupoEmpresas {
  const GrupoEmpresas({required this.pontosApoio, required this.empresas});

  /// Nomes das filiais; a primeira é a central.
  final List<String> pontosApoio;
  final List<EmpresaGrupo> empresas;

  String get central => pontosApoio.first;

  EmpresaGrupo? empresa(String codigo) {
    for (final e in empresas) {
      if (e.codigo == codigo) return e;
    }
    return null;
  }

  List<EmpresaGrupo> doPonto(String ponto) => [for (final e in empresas) if (e.pontoApoio == ponto && e.ativo) e];

  List<EmpresaGrupo> get ativas => [for (final e in empresas) if (e.ativo) e];
}
