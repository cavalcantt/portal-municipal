import 'package:flutter/material.dart';

import 'modulo.dart';

/// Nome antigo, mantido para o código da Educação e do portal da prefeitura.
typedef Municipio = Organizacao;

/// Quem usa a plataforma: uma prefeitura ou uma empresa privada. Cada uma tem a
/// sua configuração (nome, cor, brasão ou logo) e o seu contrato (quais
/// módulos estão liberados).
@immutable
class Organizacao {
  const Organizacao({
    required this.nome,
    required this.uf,
    required this.modulosContratados,
    this.corPrincipal = const Color(0xFF4F5BD5),
    this.brasao,
    this.tipo = TipoOrganizacao.prefeitura,
    this.cidade,
    this.ramo,
  });

  final TipoOrganizacao tipo;

  /// Cidade da empresa (na prefeitura, a cidade é o próprio [nome]).
  final String? cidade;

  /// Ramo da empresa, usado nos textos de ajuda (ex.: "Serviços funerários").
  final String? ramo;

  bool get ehEmpresa => tipo == TipoOrganizacao.empresa;

  final String nome;
  final String uf;

  /// Módulos que a prefeitura contratou. Os outros aparecem no menu como
  /// "disponível para contratar", sem abrir.
  final Set<ModuloId> modulosContratados;

  final Color corPrincipal;

  /// Caminho do brasão em assets (opcional).
  final String? brasao;

  String get nomeCompleto => ehEmpresa ? nome : 'Prefeitura de $nome';
  String get cidadeUf => '${cidade ?? nome} / $uf';

  bool contratou(ModuloId id) => modulosContratados.contains(id);
}
