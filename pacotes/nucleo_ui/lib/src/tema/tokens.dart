import 'package:flutter/material.dart';

/// Cores da plataforma. A cor principal vem do município; o resto é fixo.
abstract final class Cores {
  static const fundo = Color(0xFFF6F8FC);
  static const superficie = Color(0xFFFFFFFF);
  static const borda = Color(0xFFE6EBF3);
  static const bordaForte = Color(0xFFD0D9E8);

  static const texto = Color(0xFF0F172A);
  static const textoSuave = Color(0xFF52607A);
  static const textoFraco = Color(0xFF8B97AD);

  static const primaria = Color(0xFF4B57E8);
  static const primariaSuave = Color(0xFFEEF0FF);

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
  static const p = 10.0;
  static const m = 14.0;
  static const g = 20.0;
  static const xg = 24.0;
  static const total = 999.0;
}

/// Larguras em que o layout muda.
abstract final class Quebra {
  /// Abaixo disso: celular (menu vira gaveta).
  static const celular = 720.0;

  /// Acima disso: menu lateral fixo e grade de 4 colunas.
  static const largo = 1180.0;
}

/// Sombras em camadas inspiradas em Soft UI: profundidade difusa e azulada sem peso.
abstract final class Sombras {
  static const leve = <BoxShadow>[
    BoxShadow(color: Color(0x0D0F172A), blurRadius: 20, offset: Offset(0, 6)),
    BoxShadow(color: Color(0x064B57E8), blurRadius: 8, offset: Offset(0, 2)),
  ];

  static const media = <BoxShadow>[
    BoxShadow(color: Color(0x160F172A), blurRadius: 28, offset: Offset(0, 12)),
    BoxShadow(color: Color(0x0A4B57E8), blurRadius: 10, offset: Offset(0, 3)),
  ];

  static const hover = <BoxShadow>[
    BoxShadow(color: Color(0x1C0F172A), blurRadius: 34, offset: Offset(0, 14)),
    BoxShadow(color: Color(0x144B57E8), blurRadius: 14, offset: Offset(0, 5)),
  ];

  static List<BoxShadow> flutuante(Color cor) => [
    BoxShadow(color: cor.withValues(alpha: 0.28), blurRadius: 16, offset: const Offset(0, 6)),
    const BoxShadow(color: Color(0x0D0F172A), blurRadius: 6, offset: Offset(0, 2)),
  ];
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
