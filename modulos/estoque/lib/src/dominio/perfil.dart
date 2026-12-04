import 'package:nucleo/nucleo.dart';

/// Como a pessoa usa o app no celular.
enum PerfilCelular {
  /// Quem anda pelo galpão: ler a tag ou o QR, dar entrada, saída,
  /// transferência e contar. Nada de cadastro nem de cotação.
  operacao,

  /// Quem acompanha: dinheiro no estoque, cotações, pendências e o mapa.
  gestao,
}

/// Almoxarife e equipe operacional usam o celular para executar; os demais
/// cargos acompanham. No computador todos continuam vendo tudo.
PerfilCelular perfilDoCargo(Cargo? cargo) => switch (cargo) {
  Cargo.almoxarife || Cargo.operacional => PerfilCelular.operacao,
  _ => PerfilCelular.gestao,
};
