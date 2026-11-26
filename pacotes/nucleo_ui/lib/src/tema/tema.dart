import 'package:flutter/material.dart';

import 'tokens.dart';

/// Tema único da plataforma. [primaria] é a cor da prefeitura.
ThemeData temaPlataforma({Color primaria = Cores.primaria}) {
  final esquema = ColorScheme.fromSeed(
    seedColor: primaria,
    primary: primaria,
    surface: Cores.superficie,
  );
  const textos = TextTheme(
    headlineSmall: TextStyle(fontSize: 24, fontWeight: FontWeight.w700, color: Cores.texto, letterSpacing: -.3),
    titleLarge: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: Cores.texto),
    titleMedium: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: Cores.texto),
    bodyLarge: TextStyle(fontSize: 15, color: Cores.texto, height: 1.45),
    bodyMedium: TextStyle(fontSize: 14, color: Cores.texto, height: 1.45),
    bodySmall: TextStyle(fontSize: 12.5, color: Cores.textoSuave, height: 1.4),
    labelLarge: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
  );
  final bordaCampo = OutlineInputBorder(
    borderRadius: BorderRadius.circular(Raio.m),
    borderSide: const BorderSide(color: Cores.borda),
  );
  return ThemeData(
    useMaterial3: true,
    colorScheme: esquema,
    scaffoldBackgroundColor: Cores.fundo,
    textTheme: textos,
    dividerColor: Cores.borda,
    dividerTheme: const DividerThemeData(color: Cores.borda, space: 1, thickness: 1),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Cores.superficie,
      isDense: true,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      border: bordaCampo,
      enabledBorder: bordaCampo,
      focusedBorder: bordaCampo.copyWith(borderSide: BorderSide(color: primaria, width: 1.6)),
      hintStyle: const TextStyle(color: Cores.textoFraco),
    ),
    // todo botão tem a mesma altura, a mesma largura mínima e o mesmo raio
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size(Medidas.botaoLarguraMinima, Medidas.botao),
        padding: const EdgeInsets.symmetric(horizontal: 20),
        textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(Raio.m)),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(Medidas.botaoLarguraMinima, Medidas.botao),
        padding: const EdgeInsets.symmetric(horizontal: 20),
        textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
        side: const BorderSide(color: Cores.bordaForte),
        foregroundColor: Cores.texto,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(Raio.m)),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        minimumSize: const Size(0, Medidas.botao),
        padding: const EdgeInsets.symmetric(horizontal: 14),
        textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(Raio.m)),
      ),
    ),
    chipTheme: ChipThemeData(
      side: const BorderSide(color: Cores.borda),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(Raio.total)),
      labelStyle: const TextStyle(fontSize: 13, color: Cores.texto),
    ),
    tooltipTheme: TooltipThemeData(
      decoration: BoxDecoration(color: Cores.texto, borderRadius: BorderRadius.circular(Raio.p)),
      textStyle: const TextStyle(color: Colors.white, fontSize: 12.5),
    ),
  );
}
