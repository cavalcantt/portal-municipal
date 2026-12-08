import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:nucleo/nucleo.dart';
import 'package:nucleo_ui/nucleo_ui.dart';

import '../dados/providers.dart';
import '../dominio/placa.dart';

/// O que abre quando alguém lê a placa (/i/EST-0001): conta a leitura e vai
/// direto para a operação. Placa desativada ou desconhecida mostra o motivo.
class ResolverPlacaTela extends ConsumerStatefulWidget {
  const ResolverPlacaTela({super.key, required this.codigo});
  final String codigo;

  @override
  ConsumerState<ResolverPlacaTela> createState() => _ResolverPlacaTelaState();
}

class _ResolverPlacaTelaState extends ConsumerState<ResolverPlacaTela> {
  String? _problema;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _resolver());
  }

  void _resolver() {
    if (!mounted) return;
    final codigo = widget.codigo.toUpperCase();
    final placa = ref.read(placasProvider).where((p) => p.codigo == codigo).firstOrNull;
    if (placa == null) return setState(() => _problema = 'A placa $codigo não está cadastrada. Avise o responsável pelo estoque.');
    if (!placa.ativa) return setState(() => _problema = 'A placa $codigo está desativada.');
    final acao = RegrasPlaca.acao(placa.acao, ref.read(acoesPlacaProvider));
    if (acao == null) return setState(() => _problema = 'A ação desta placa não está contratada.');
    ref.read(placasProvider.notifier).registrarLeitura(codigo, quem: ref.read(usuarioProvider)?.nome);
    context.go(acao.rota(placa.local, placa.endereco, placa.codigo));
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: Center(
      child: Padding(
        padding: const EdgeInsets.all(Espaco.xg),
        child: _problema == null
            ? const Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: Espaco.g),
                  Text('Abrindo a placa...'),
                ],
              )
            : ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 420),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.nfc_rounded, size: 48, color: Cores.alerta),
                    const SizedBox(height: Espaco.g),
                    Text(_problema!, textAlign: TextAlign.center, style: Theme.of(context).textTheme.titleMedium),
                    const SizedBox(height: Espaco.g),
                    FilledButton(onPressed: () => context.go('/'), child: const Text('Ir para o início')),
                  ],
                ),
              ),
      ),
    ),
  );
}
