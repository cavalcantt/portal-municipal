import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nucleo/nucleo.dart';
import 'package:nucleo_ui/nucleo_ui.dart';

/// Perfis da demonstração (enquanto o login com gov.br não entra).
const perfisDemonstracao = [
  Usuario(nome: 'Ana Paula Ribeiro', cargo: Cargo.secretario, modulos: {ModuloId.educacao}),
  Usuario(nome: 'Márcia Regina Lopes', cargo: Cargo.diretor, modulos: {ModuloId.educacao}, unidade: 'EMEB Dr. Antônio Pinto de Oliveira'),
];

/// Entrada do portal.
class EntrarTela extends ConsumerWidget {
  const EntrarTela({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final m = ref.watch(municipioProvider);
    final t = Theme.of(context).textTheme;
    final cor = Theme.of(context).colorScheme.primary;
    return Scaffold(
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(Espaco.gg),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Superficie(
              padding: const EdgeInsets.all(Espaco.xg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 52,
                    height: 52,
                    decoration: BoxDecoration(color: cor, borderRadius: BorderRadius.circular(Raio.g)),
                    child: const Icon(Icons.account_balance_rounded, color: Colors.white, size: 28),
                  ),
                  const SizedBox(height: Espaco.g),
                  Text(m.nomeCompleto, style: t.headlineSmall),
                  Text('Portal de gestão municipal', style: t.bodyMedium?.copyWith(color: Cores.textoSuave)),
                  const SizedBox(height: Espaco.gg),
                  FilledButton.icon(
                    style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(48)),
                    onPressed: null,
                    icon: const Icon(Icons.verified_user_outlined),
                    label: const Text('Entrar com gov.br (em breve)'),
                  ),
                  const SizedBox(height: Espaco.gg),
                  Text('DEMONSTRAÇÃO', style: t.bodySmall?.copyWith(fontWeight: FontWeight.w700, letterSpacing: 1)),
                  const SizedBox(height: Espaco.p),
                  for (final u in perfisDemonstracao)
                    Padding(
                      padding: const EdgeInsets.only(bottom: Espaco.p),
                      child: OutlinedButton(
                        style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(56), alignment: Alignment.centerLeft),
                        onPressed: () => ref.read(usuarioProvider.notifier).entrar(u),
                        child: Row(
                          children: [
                            CircleAvatar(radius: 16, backgroundColor: cor.withValues(alpha: .12), child: Text(u.iniciais, style: TextStyle(fontSize: 12, color: cor, fontWeight: FontWeight.w700))),
                            const SizedBox(width: Espaco.m),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(u.nome, style: t.bodyMedium?.copyWith(fontWeight: FontWeight.w600)),
                                  Text(u.cargo.rotulo, style: t.bodySmall),
                                ],
                              ),
                            ),
                            const Icon(Icons.arrow_forward_rounded, size: 18),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
