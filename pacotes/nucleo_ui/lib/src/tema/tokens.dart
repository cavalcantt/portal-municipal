import 'package:flutter/material.dart';

/// Cores da plataforma. A cor principal vem do município; o resto é fixo.
abstract final class Cores {
  static const fundo = Color(0xFFF5F6FA);
  static const superficie = Color(0xFFFFFFFF);
  static const borda = Color(0xFFE4E6EF);
  static const bordaForte = Color(0xFFCDD1DE);

  static const texto = Color(0xFF1B1F36);
  static const textoSuave = Color(0xFF5E6380);
  static const textoFraco = Color(0xFF9195AD);

  static const primaria = Color(0xFF4F5BD5);
  static const primariaSuave = Color(0xFFEEF0FD);

  static const sucesso = Color(0xFF1E9E6A);
  static const sucessoSuave = Color(0xFFE6F6EF);
  static const alerta = Color(0xFFD98A0F);
  static const alertaSuave = Color(0xFFFDF3E1);
  static const perigo = Color(0xFFD64545);
  static const perigoSuave = Color(0xFFFCEAEA);
  static const info = Color(0xFF2F80ED);
  static const infoSuave = Color(0xFFE8F1FD);
  static const inclusao = Color(0xFF8257E6);
  static const inclusaoSuave = Color(0xFFF1ECFD);
}

/// Espaçamentos (múltiplos de 4).
abstract final class Espaco {
  static const xs = 4.0;
  static const p = 8.0;
  static const m = 12.0;
  static const g = 16.0;
  static const gg = 24.0;
  static const xg = 32.0;
}

abstract final class Raio {
  static const p = 8.0;
  static const m = 12.0;
  static const g = 16.0;
  static const total = 999.0;
}

/// Larguras em que o layout muda.
abstract final class Quebra {
  /// Abaixo disso: celular (menu vira gaveta).
  static const celular = 720.0;

  /// Acima disso: menu lateral fixo e grade de 4 colunas.
  static const largo = 1180.0;
}

/// Sombras. O padrão dos cartões é a elevação 1,5 (entre a 1 e a 2 do
/// Material): dá destaque sem borda e sem peso.
abstract final class Sombras {
  static final leve = BoxShadow.lerpList(kElevationToShadow[1], kElevationToShadow[2], .5)!;
  static final media = kElevationToShadow[4]!;
}

/// Tamanhos padrão de peças repetidas (todas as telas usam os mesmos).
abstract final class Medidas {
  /// Altura de todo botão.
  static const botao = 44.0;

  /// Largura mínima de todo botão.
  static const botaoLarguraMinima = 120.0;

  /// Altura mínima do cartão de lista: todos do mesmo tamanho (só cresce
  /// se o texto precisar de mais linhas).
  static const cartaoLista = 112.0;

  /// Modal: fração da tela (largura e altura) e limites.
  static const modalLargura = .56;
  static const modalAltura = .76;
  static const modalLarguraMinima = 560.0;
  static const modalLarguraMaxima = 960.0;
}
