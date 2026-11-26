import 'package:flutter/material.dart';

import 'modulo.dart';

/// A prefeitura que usa a plataforma. Cada município tem a sua configuração
/// (nome, cor, brasão) e o seu contrato (quais módulos estão liberados).
@immutable
class Municipio {
  const Municipio({
    required this.nome,
    required this.uf,
    required this.modulosContratados,
    this.corPrincipal = const Color(0xFF4F5BD5),
    this.brasao,
  });

  final String nome;
  final String uf;

  /// Módulos que a prefeitura contratou. Os outros aparecem no menu como
  /// "disponível para contratar", sem abrir.
  final Set<ModuloId> modulosContratados;

  final Color corPrincipal;

  /// Caminho do brasão em assets (opcional).
  final String? brasao;

  String get nomeCompleto => 'Prefeitura de $nome';
  String get cidadeUf => '$nome / $uf';

  bool contratou(ModuloId id) => modulosContratados.contains(id);
}
