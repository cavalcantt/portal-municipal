import 'package:estoque/estoque.dart';
import 'package:equipe/equipe.dart';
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

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // no app Android: pergunta uma vez se o aparelho tem NFC ligado
  await prepararNfc();
  // banco da plataforma (login e dados reais)
  await iniciarSupabase();
  // endereços sem # (/i/EST-0001), para o link gravado nas placas
  usePathUrlStrategy();
  if (kIsWeb) SemanticsBinding.instance.ensureSemantics();
  // link de demonstração: ?demo=1 já entra como o usuário padrão (Guilherme Cardassi)
  final demo = Uri.base.queryParameters['demo'] == '1';
  runApp(
    ProviderScope(
      overrides: [organizacaoProvider.overrideWith((ref) => ref.watch(empresaEditadaProvider) ?? organizacaoAtual), ...integracoes, if (demo) usuarioProvider.overrideWith(_EntradaDemo.new)],
      child: const PortalEmpresasApp(),
    ),
  );
}

/// Sessão já aberta como o primeiro profissional (o usuário padrão).
class _EntradaDemo extends UsuarioNotifier {
  @override
  Usuario? build() {
    final p = ref.read(profissionaisProvider).first;
    final telas = [for (final g in ref.read(telasDoPortalProvider)) ...g.telas];
    return RegrasAcesso.usuarioDe(p, telas, ref.read(regrasCargoProvider));
  }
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
