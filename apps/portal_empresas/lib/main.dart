import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_web_plugins/url_strategy.dart';
import 'package:nucleo/nucleo.dart';
import 'package:nucleo_ui/nucleo_ui.dart';

import 'integracoes.dart';
import 'organizacoes.dart';
import 'rotas.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  // endereços sem # (/i/EST-0001), para o link gravado nas placas
  usePathUrlStrategy();
  if (kIsWeb) SemanticsBinding.instance.ensureSemantics();
  runApp(ProviderScope(overrides: [organizacaoProvider.overrideWithValue(organizacaoAtual), ...integracoes], child: const PortalEmpresasApp()));
}

class PortalEmpresasApp extends ConsumerWidget {
  const PortalEmpresasApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final org = ref.watch(organizacaoProvider);
    return MaterialApp.router(
      title: '${org.nome} · Gestão',
      debugShowCheckedModeBanner: false,
      theme: temaPlataforma(primaria: org.corPrincipal),
      routerConfig: ref.watch(rotasProvider),
      locale: const Locale('pt', 'BR'),
      supportedLocales: const [Locale('pt', 'BR')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
    );
  }
}
