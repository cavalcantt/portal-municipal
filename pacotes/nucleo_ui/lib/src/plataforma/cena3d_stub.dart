import 'package:flutter/widgets.dart';

/// Fora da web não há Three.js.
Future<bool> prepararCena3d() async => false;

/// Uma cena aberta. Fora da web nada acontece.
class Cena3d {
  Cena3d._();

  static Cena3d criar(Object elemento, String dados, void Function(String tipo, String chave) aoEvento) => Cena3d._();

  void atualizar(String dados) {}
  void focar(String alvo) {}
  void selecionar(String? chave) {}
  void destruir() {}
}

Widget vistaCena3d(void Function(Object elemento) aoCriar) => const SizedBox.shrink();
