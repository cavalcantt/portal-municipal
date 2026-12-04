import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nucleo/nucleo.dart';

import '../dominio/folha.dart';
import '../dominio/pessoas.dart';
import 'demo_rh.dart';

final colaboradoresProvider = NotifierProvider<ColaboradoresNotifier, List<Colaborador>>(ColaboradoresNotifier.new);

class ColaboradoresNotifier extends Notifier<List<Colaborador>> {
  @override
  List<Colaborador> build() => equipeDemo(ref.read(hojeProvider));

  Colaborador? porMatricula(String m) => state.where((c) => c.matricula == m).firstOrNull;
}

final escalaProvider = NotifierProvider<EscalaNotifier, Escala>(EscalaNotifier.new);

class EscalaNotifier extends Notifier<Escala> {
  @override
  Escala build() => escalaDemo(ref.read(hojeProvider));

  /// Põe a pessoa no turno (cobrir um buraco). Quem é 12x36 e trabalhou no
  /// turno anterior não pode emendar: o sistema bloqueia.
  void escalar(DateTime dia, Turno turno, String matricula) {
    final anterior = turno == Turno.dia ? (dia.subtract(const Duration(days: 1)), Turno.noite) : (dia, Turno.dia);
    if (state[anterior]?.contains(matricula) ?? false) throw StateError('Essa pessoa trabalhou no turno anterior: precisa das 36h de descanso');
    state = {
      ...state,
      (dia, turno): [...?state[(dia, turno)], matricula],
    };
  }
}

final vencimentosProvider = Provider<List<Vencimento>>((ref) => vencimentos(ref.watch(colaboradoresProvider), ref.watch(hojeProvider)));

final holeritesProvider = Provider<List<Holerite>>((ref) => [for (final c in ref.watch(colaboradoresProvider)) calcularHolerite(c)]);
