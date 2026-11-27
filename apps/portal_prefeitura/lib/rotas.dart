import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:nucleo/nucleo.dart';

import 'casca.dart';
import 'catalogo.dart';
import 'entrar_tela.dart';

/// Rotas do portal: a tela de entrada e, dentro da casca (menu), as telas
/// dos módulos que o município contratou e a pessoa pode abrir.
final rotasProvider = Provider<GoRouter>((ref) {
  final municipio = ref.watch(municipioProvider);
  final mudouUsuario = ValueNotifier(0);
  ref.listen(usuarioProvider, (_, _) => mudouUsuario.value++);
  ref.onDispose(mudouUsuario.dispose);

  final telas = [
    for (final m in catalogoModulos.values)
      if (municipio.contratou(m.id)) ...m.todasAsTelas.map((t) => (m.id, t)),
  ];

  return GoRouter(
    initialLocation: '/educacao',
    refreshListenable: mudouUsuario,
    redirect: (context, estado) {
      final usuario = ref.read(usuarioProvider);
      final naEntrada = estado.matchedLocation == '/entrar';
      if (usuario == null) return naEntrada ? null : '/entrar';
      if (naEntrada) return _primeiraTela(usuario, municipio) ?? '/sem-acesso';
      return null;
    },
    routes: [
      GoRoute(path: '/entrar', builder: (_, _) => const EntrarTela()),
      GoRoute(path: '/sem-acesso', builder: (_, _) => const _SemAcesso()),
      ShellRoute(
        builder: (context, estado, filho) => Casca(caminho: estado.uri.path, child: filho),
        routes: [
          for (final (modulo, tela) in telas)
            GoRoute(
              path: tela.caminho,
              redirect: (context, _) {
                final u = ref.read(usuarioProvider);
                if (u == null) return '/entrar';
                return u.podeAbrir(modulo) && u.podeVer(tela) ? null : '/sem-acesso';
              },
              pageBuilder: (context, _) {
                final semAnim = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
                return CustomTransitionPage(
                  transitionDuration: semAnim ? Duration.zero : const Duration(milliseconds: 180),
                  reverseTransitionDuration: semAnim ? Duration.zero : const Duration(milliseconds: 140),
                  child: tela.construir(context),
                  transitionsBuilder: (_, a, _, filho) {
                    if (semAnim) return filho;
                    final curva = CurvedAnimation(parent: a, curve: Curves.easeOutCubic);
                    return FadeTransition(
                      opacity: curva,
                      child: SlideTransition(
                        position: Tween(begin: const Offset(0, 0.012), end: Offset.zero).animate(curva),
                        child: filho,
                      ),
                    );
                  },
                );
              },
            ),
        ],
      ),
    ],
  );
});

String? _primeiraTela(Usuario u, Municipio m) {
  for (final mod in catalogoModulos.values) {
    if (!m.contratou(mod.id) || !u.podeAbrir(mod.id)) continue;
    for (final tela in mod.todasAsTelas) {
      if (u.podeVer(tela)) return tela.caminho;
    }
  }
  return null;
}

class _SemAcesso extends StatelessWidget {
  const _SemAcesso();

  @override
  Widget build(BuildContext context) => const Scaffold(
    body: Center(child: Text('Seu cargo não tem acesso a esta tela. Fale com o administrador da prefeitura.')),
  );
}
