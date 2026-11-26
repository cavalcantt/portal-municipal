import 'package:flutter/foundation.dart';

import 'modulo.dart';

/// Servidor logado. O cargo e os módulos vêm do cadastro da prefeitura,
/// nunca de algo que a própria pessoa edita.
@immutable
class Usuario {
  const Usuario({
    required this.nome,
    required this.cargo,
    required this.modulos,
    this.unidade,
  });

  final String nome;
  final Cargo cargo;

  /// Módulos que esta pessoa pode abrir (dentro dos contratados).
  final Set<ModuloId> modulos;

  /// Escola ou unidade, quando a pessoa trabalha numa só (diretor, coordenador).
  final String? unidade;

  String get primeiroNome => nome.split(' ').first;

  String get iniciais {
    final partes = nome.trim().split(RegExp(r'\s+'));
    if (partes.length == 1) return partes.first.substring(0, 1).toUpperCase();
    return (partes.first[0] + partes.last[0]).toUpperCase();
  }

  bool podeAbrir(ModuloId id) => modulos.contains(id);

  bool podeVer(TelaModulo tela) => tela.cargos == null || tela.cargos!.contains(cargo);
}
