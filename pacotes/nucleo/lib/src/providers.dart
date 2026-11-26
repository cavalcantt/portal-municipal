import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'municipio.dart';
import 'usuario.dart';

/// Município em uso. O app sobrescreve na inicialização (cada cidade tem o seu).
final municipioProvider = Provider<Municipio>(
  (ref) => throw UnimplementedError('defina o municipioProvider no app'),
);

/// Pessoa logada (nulo = ninguém entrou).
final usuarioProvider = NotifierProvider<UsuarioNotifier, Usuario?>(UsuarioNotifier.new);

class UsuarioNotifier extends Notifier<Usuario?> {
  @override
  Usuario? build() => null;

  void entrar(Usuario usuario) => state = usuario;
  void sair() => state = null;
}

/// "Hoje" da plataforma. Fica num provider para os testes e a demonstração
/// usarem uma data fixa.
final hojeProvider = Provider<DateTime>((ref) => DateTime.now());
