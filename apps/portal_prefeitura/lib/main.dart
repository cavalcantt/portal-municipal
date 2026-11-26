import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nucleo/nucleo.dart';
import 'package:nucleo_ui/nucleo_ui.dart';

import 'municipios.dart';
import 'rotas.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  // Web: liga a acessibilidade desde o início (leitor de tela), sem a pessoa
  // ter que achar o botão escondido do Flutter.
  if (kIsWeb) SemanticsBinding.instance.ensureSemantics();
  runApp(
    ProviderScope(
      overrides: [municipioProvider.overrideWithValue(municipioAtual)],
      child: const PortalPrefeituraApp(),
    ),
  );
}

class PortalPrefeituraApp extends ConsumerWidget {
  const PortalPrefeituraApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final municipio = ref.watch(municipioProvider);
    return MaterialApp.router(
      title: municipio.nomeCompleto,
      debugShowCheckedModeBanner: false,
      theme: temaPlataforma(primaria: municipio.corPrincipal),
      routerConfig: ref.watch(rotasProvider),
      locale: const Locale('pt', 'BR'),
      supportedLocales: const [Locale('pt', 'BR')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
    );
  }
}
