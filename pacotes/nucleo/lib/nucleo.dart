/// Núcleo da plataforma: o que todos os módulos usam.
///
/// Regra: o núcleo não conhece nenhum módulo. Cada módulo se descreve com uma
/// [DefinicaoModulo] e o app junta as definições dos módulos contratados.
library;

export 'src/modulo.dart';
export 'src/municipio.dart';
export 'src/providers.dart';
export 'src/usuario.dart';
