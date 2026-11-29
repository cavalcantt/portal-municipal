import 'package:cadastros/cadastros.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:nucleo/nucleo.dart';
import 'package:nucleo_ui/nucleo_ui.dart';

import '../dados/providers.dart';
import '../dominio/motor.dart';
import 'apoio.dart';
import 'assistente_estoque.dart';
import 'formularios.dart';

/// Início de quem opera o galpão: em cima o que precisa de ação, no meio os
/// botões do dia a dia (saída, ler, entrada) e embaixo o que acabou de
/// acontecer. Só execução: cadastro e cotação ficam no computador.
class PainelOperacao extends ConsumerWidget {
  const PainelOperacao({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = Theme.of(context).textTheme;
    final cad = ref.watch(cadastrosProvider);
    final motor = ref.watch(motorProvider);
    final alertas = ref.watch(alertasProvider);
    final hoje = ref.watch(hojeProvider);
    final usuario = ref.watch(usuarioProvider);

    final repor = alertas.where((a) => a.tipo == TipoAlerta.semSaldo || a.tipo == TipoAlerta.abaixoMinimo).toList();
    final vencendo = alertas.where((a) => a.tipo == TipoAlerta.vencido || a.tipo == TipoAlerta.vencendo).toList();
    final doDia = [
      for (final m in motor.movimentos)
        if (m.quando.year == hoje.year && m.quando.month == hoje.month && m.quando.day == hoje.day) m,
    ];
    final ultimos = motor.movimentos.toList()..sort((a, b) => b.quando.compareTo(a.quando));

    return ListView(
      padding: const EdgeInsets.fromLTRB(Espaco.g, Espaco.p, Espaco.g, Espaco.gg),
      children: [
        Text('${Formato.saudacao(hoje)},', style: t.bodyMedium),
        Text(
          usuario?.primeiroNome ?? 'tudo certo',
          style: t.headlineSmall?.copyWith(fontSize: 30, fontWeight: FontWeight.w800, letterSpacing: -.6),
        ),
        const SizedBox(height: Espaco.g),

        // o número que importa para quem opera: o que está pedindo ação
        _Destaque(pendentes: repor.length + vencendo.length, lancamentos: doDia.length),
        const SizedBox(height: Espaco.g),

        // os três botões do dia a dia, como nos apps de carteira
        Row(
          children: [
            Expanded(child: _Acao(icone: Icons.north_east_rounded, rotulo: 'Saída', aoTocar: () => abrirSaida(context, ref))),
            const SizedBox(width: Espaco.m),
            _Ler(aoTocar: () => context.go('/estoque/leitor')),
            const SizedBox(width: Espaco.m),
            Expanded(child: _Acao(icone: Icons.south_west_rounded, rotulo: 'Entrada', aoTocar: () => abrirEntrada(context, ref))),
          ],
        ),
        const SizedBox(height: Espaco.m),
        Row(
          children: [
            Expanded(child: _Acao(icone: Icons.swap_horiz_rounded, rotulo: 'Transferir', aoTocar: () => abrirTransferencia(context, ref))),
            const SizedBox(width: Espaco.m),
            Expanded(child: _Acao(icone: Icons.fact_check_outlined, rotulo: 'Contar', aoTocar: () => context.go('/estoque/inventario'))),
          ],
        ),
        const SizedBox(height: Espaco.g),

        Superficie(
          onTap: () => abrirAssistenteEstoque(context, ref),
          padding: const EdgeInsets.all(Espaco.m),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(color: Theme.of(context).colorScheme.primary.withValues(alpha: .10), shape: BoxShape.circle),
                child: Icon(Icons.auto_awesome_outlined, color: Theme.of(context).colorScheme.primary),
              ),
              const SizedBox(width: Espaco.m),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Pergunte ao estoque', style: t.titleMedium),
                    Text('"O que está faltando?" · "Quanto tenho de papel A4?"', style: t.bodySmall),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right_rounded, color: Cores.textoFraco),
            ],
          ),
        ),

        if (repor.isNotEmpty) ...[
          const SizedBox(height: Espaco.gg),
          _Titulo(texto: 'Precisa repor', contagem: repor.length, aoVer: () => context.go('/estoque/itens')),
          const SizedBox(height: Espaco.m),
          for (final a in repor.take(4))
            Padding(
              padding: const EdgeInsets.only(bottom: Espaco.p),
              child: CartaoItem(
                inicio: IconeCategoria(cad.item(a.item)?.categoria ?? cad.categorias.first, cor: corAlerta(a.tipo)),
                titulo: cad.item(a.item)?.rotulo ?? a.item,
                subtitulo: a.explicacao,
                direita: FilledButton.tonal(onPressed: () => abrirEntrada(context, ref, item: a.item), child: const Text('Entrada')),
              ),
            ),
        ],

        if (vencendo.isNotEmpty) ...[
          const SizedBox(height: Espaco.g),
          _Titulo(texto: 'Vencendo', contagem: vencendo.length, aoVer: () => context.go('/estoque/validade')),
          const SizedBox(height: Espaco.m),
          for (final a in vencendo.take(3))
            Padding(
              padding: const EdgeInsets.only(bottom: Espaco.p),
              child: CartaoItem(
                inicio: const Icon(Icons.schedule_rounded, color: Cores.alerta, size: 28),
                titulo: cad.item(a.item)?.rotulo ?? a.item,
                subtitulo: a.explicacao,
              ),
            ),
        ],

        const SizedBox(height: Espaco.gg),
        _Titulo(texto: 'Últimos lançamentos', aoVer: () => context.go('/estoque/movimentacoes')),
        const SizedBox(height: Espaco.m),
        Superficie(
          padding: const EdgeInsets.all(Espaco.g),
          child: ultimos.isEmpty
              ? const Text('Nada lançado ainda.')
              : LinhaDoTempo(eventos: [for (final m in ultimos.take(6)) eventoDoMovimento(m, cad, motor)], agora: hoje, limite: 6),
        ),
      ],
    );
  }
}

/// O cartão de cima: quantas pendências e quantos lançamentos hoje.
class _Destaque extends StatelessWidget {
  const _Destaque({required this.pendentes, required this.lancamentos});
  final int pendentes;
  final int lancamentos;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final cor = Theme.of(context).colorScheme.primary;
    final tudoCerto = pendentes == 0;
    return Container(
      padding: const EdgeInsets.all(Espaco.gg - 2),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(Raio.xg),
        gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color.lerp(cor, Colors.black, .18)!, cor]),
        boxShadow: Sombras.media,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            tudoCerto ? 'Nada pendente' : 'Pedem a sua ação',
            style: t.bodyMedium?.copyWith(color: Colors.white70),
          ),
          const SizedBox(height: Espaco.xs),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                tudoCerto ? 'tudo certo' : '$pendentes',
                style: t.headlineSmall?.copyWith(fontSize: tudoCerto ? 34 : 54, color: Colors.white, fontWeight: FontWeight.w800, height: 1),
              ),
              if (!tudoCerto) ...[
                const SizedBox(width: Espaco.p),
                Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Text('itens', style: t.bodyLarge?.copyWith(color: Colors.white70)),
                ),
              ],
            ],
          ),
          const SizedBox(height: Espaco.m),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: Espaco.m, vertical: 6),
            decoration: BoxDecoration(color: Colors.white.withValues(alpha: .18), borderRadius: BorderRadius.circular(Raio.total)),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.bolt_rounded, size: 16, color: Colors.white),
                const SizedBox(width: 4),
                Text(
                  '${Formato.plural(lancamentos, 'lançamento')} hoje',
                  style: t.bodySmall?.copyWith(color: Colors.white, fontWeight: FontWeight.w700),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Botão quadrado de ação do dia a dia.
class _Acao extends StatelessWidget {
  const _Acao({required this.icone, required this.rotulo, required this.aoTocar});
  final IconData icone;
  final String rotulo;
  final VoidCallback aoTocar;

  @override
  Widget build(BuildContext context) => Superficie(
    onTap: aoTocar,
    padding: const EdgeInsets.symmetric(vertical: Espaco.g, horizontal: Espaco.p),
    child: Column(
      children: [
        Icon(icone, color: Theme.of(context).colorScheme.primary),
        const SizedBox(height: 6),
        Text(rotulo, textAlign: TextAlign.center, style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w700)),
      ],
    ),
  );
}

/// O botão do meio: ler a placa ou o código, que é o caminho mais usado.
class _Ler extends StatelessWidget {
  const _Ler({required this.aoTocar});
  final VoidCallback aoTocar;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: 'Ler placa ou código',
    child: Material(
      color: Cores.texto,
      shape: const CircleBorder(),
      elevation: 3,
      shadowColor: Colors.black38,
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: aoTocar,
        child: const SizedBox(width: 74, height: 74, child: Icon(Icons.qr_code_scanner_rounded, color: Colors.white, size: 30)),
      ),
    ),
  );
}

class _Titulo extends StatelessWidget {
  const _Titulo({required this.texto, this.contagem, this.aoVer});
  final String texto;
  final int? contagem;
  final VoidCallback? aoVer;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Row(
      children: [
        Expanded(
          child: Text(
            contagem == null ? texto : '$texto · $contagem',
            style: t.titleLarge?.copyWith(fontWeight: FontWeight.w800),
          ),
        ),
        if (aoVer != null) TextButton(onPressed: aoVer, child: const Text('Ver todos')),
      ],
    );
  }
}
