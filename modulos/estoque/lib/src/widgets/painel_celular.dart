import 'package:cadastros/cadastros.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:nucleo/nucleo.dart';
import 'package:nucleo_ui/nucleo_ui.dart';

import '../dados/providers.dart';
import '../dominio/motor.dart';
import '../dominio/movimento.dart';
import 'apoio.dart';
import 'ficha_item.dart';
import 'formularios.dart';

/// Início no celular: só cartões. Os números do estoque, os atalhos de
/// lançamento, o que precisa de atenção e os últimos lançamentos.
class PainelCelular extends ConsumerWidget {
  const PainelCelular({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = Theme.of(context).textTheme;
    final motor = ref.watch(motorProvider);
    final cad = ref.watch(cadastrosProvider);
    final alertas = ref.watch(alertasProvider);
    final movimentos = [...ref.watch(movimentosProvider)]..sort((a, b) => b.quando.compareTo(a.quando));
    final u = ref.watch(usuarioProvider);
    final agora = DateTime.now();

    final repor = alertas.where((a) => a.tipo == TipoAlerta.abaixoMinimo || a.tipo == TipoAlerta.semSaldo).length;
    final validade = alertas.where((a) => a.tipo == TipoAlerta.vencendo || a.tipo == TipoAlerta.vencido).length;
    final urgentes = [
      for (final a in alertas)
        if (a.tipo != TipoAlerta.parado && a.tipo != TipoAlerta.acimaMaximo) a,
    ].take(5).toList();
    final primeiroNome = (u?.nome ?? '').split(' ').first;

    return ListView(
      padding: const EdgeInsets.fromLTRB(Espaco.g, Espaco.g, Espaco.g, Espaco.xg),
      children: [
        Text('${Formato.saudacao(agora)}${primeiroNome.isEmpty ? '' : ', $primeiroNome'}', style: t.headlineSmall),
        Text('O estoque agora', style: t.bodyMedium?.copyWith(color: Cores.textoSuave)),
        const SizedBox(height: Espaco.g),
        Row(
          children: [
            Expanded(
              child: _Numero(rotulo: 'Valor em estoque', valor: Formato.moedaCurta(motor.valorTotal), icone: Icons.savings_outlined, cor: Theme.of(context).colorScheme.primary),
            ),
            const SizedBox(width: Espaco.m),
            Expanded(
              child: _Numero(
                rotulo: 'Para repor',
                valor: Formato.inteiro(repor),
                icone: Icons.trending_down_rounded,
                cor: repor > 0 ? Cores.alerta : Cores.sucesso,
                aoTocar: () => context.go('/estoque/itens'),
              ),
            ),
          ],
        ),
        const SizedBox(height: Espaco.m),
        Row(
          children: [
            Expanded(
              child: _Numero(
                rotulo: 'Validade',
                valor: Formato.inteiro(validade),
                icone: Icons.event_busy_outlined,
                cor: validade > 0 ? Cores.perigo : Cores.sucesso,
                aoTocar: () => context.go('/estoque/validade'),
              ),
            ),
            const SizedBox(width: Espaco.m),
            Expanded(
              child: _Numero(rotulo: 'Lançamentos hoje', valor: Formato.inteiro(movimentos.where((m) => _mesmoDia(m.quando, agora)).length), icone: Icons.swap_vert_rounded, cor: Cores.textoSuave),
            ),
          ],
        ),
        const SizedBox(height: Espaco.g),
        Row(
          children: [
            Expanded(
              child: _Atalho(rotulo: 'Entrada', icone: Icons.south_west_rounded, aoTocar: () => abrirEntrada(context, ref)),
            ),
            const SizedBox(width: Espaco.p),
            Expanded(
              child: _Atalho(rotulo: 'Saída', icone: Icons.north_east_rounded, aoTocar: () => abrirSaida(context, ref)),
            ),
            const SizedBox(width: Espaco.p),
            Expanded(
              child: _Atalho(rotulo: 'Ler', icone: Icons.qr_code_scanner_rounded, aoTocar: () => context.go('/estoque/leitor')),
            ),
          ],
        ),
        const SizedBox(height: Espaco.gg),
        _Titulo('Precisa de atenção', urgentes.isEmpty ? null : '${alertas.where((a) => a.tipo != TipoAlerta.parado && a.tipo != TipoAlerta.acimaMaximo).length}'),
        if (urgentes.isEmpty)
          const Superficie(
            padding: EdgeInsets.all(Espaco.g),
            child: Row(
              children: [
                Icon(Icons.check_circle_rounded, color: Cores.sucesso),
                SizedBox(width: Espaco.m),
                Expanded(child: Text('Tudo certo. Nada abaixo do mínimo nem vencendo.')),
              ],
            ),
          )
        else
          for (final a in urgentes)
            Padding(
              padding: const EdgeInsets.only(bottom: Espaco.p),
              child: _CartaoAlerta(alerta: a, nome: cad.item(a.item)?.descricao ?? a.item, aoTocar: () => abrirFichaItem(context, ref, a.item)),
            ),
        const SizedBox(height: Espaco.g),
        _Titulo('Últimos lançamentos', null, acao: TextButton(onPressed: () => context.go('/estoque/movimentacoes'), child: const Text('Ver todos'))),
        for (final m in movimentos.take(6))
          Padding(
            padding: const EdgeInsets.only(bottom: Espaco.p),
            child: _CartaoMovimento(movimento: m, nome: cad.item(m.item)?.descricao ?? m.item, quantidade: quantidadeItem(cad, m.item, m.quantidade), agora: agora),
          ),
      ],
    );
  }

  static bool _mesmoDia(DateTime a, DateTime b) => a.year == b.year && a.month == b.month && a.day == b.day;
}

class _Titulo extends StatelessWidget {
  const _Titulo(this.texto, this.contagem, {this.acao});
  final String texto;
  final String? contagem;
  final Widget? acao;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: Espaco.p),
    child: Row(
      children: [
        Flexible(child: Text(texto, style: Theme.of(context).textTheme.titleMedium, overflow: TextOverflow.ellipsis)),
        if (contagem != null) ...[const SizedBox(width: Espaco.p), Etiqueta(contagem!, cor: Cores.perigo)],
        const Spacer(),
        ?acao,
      ],
    ),
  );
}

class _Numero extends StatelessWidget {
  const _Numero({required this.rotulo, required this.valor, required this.icone, required this.cor, this.aoTocar});
  final String rotulo;
  final String valor;
  final IconData icone;
  final Color cor;
  final VoidCallback? aoTocar;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Superficie(
      padding: const EdgeInsets.all(Espaco.m + 2),
      raio: Raio.m,
      onTap: aoTocar,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icone, size: 20, color: cor),
          const SizedBox(height: Espaco.p),
          Text(valor, style: t.headlineSmall?.copyWith(fontWeight: FontWeight.w800)),
          Text(rotulo, style: t.bodySmall, maxLines: 1, overflow: TextOverflow.ellipsis),
        ],
      ),
    );
  }
}

class _Atalho extends StatelessWidget {
  const _Atalho({required this.rotulo, required this.icone, required this.aoTocar});
  final String rotulo;
  final IconData icone;
  final VoidCallback aoTocar;

  @override
  Widget build(BuildContext context) {
    final cor = Theme.of(context).colorScheme.primary;
    return Superficie(
      padding: const EdgeInsets.symmetric(vertical: Espaco.m),
      raio: Raio.m,
      onTap: aoTocar,
      child: Column(
        children: [
          Icon(icone, color: cor),
          const SizedBox(height: 4),
          Text(rotulo, style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w700)),
        ],
      ),
    );
  }
}

class _CartaoAlerta extends StatelessWidget {
  const _CartaoAlerta({required this.alerta, required this.nome, required this.aoTocar});
  final AlertaEstoque alerta;
  final String nome;
  final VoidCallback aoTocar;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final cor = switch (alerta.tipo) {
      TipoAlerta.semSaldo || TipoAlerta.vencido => Cores.perigo,
      _ => Cores.alerta,
    };
    return Superficie(
      padding: const EdgeInsets.all(Espaco.m),
      raio: Raio.m,
      onTap: aoTocar,
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(color: cor.withValues(alpha: .12), borderRadius: BorderRadius.circular(Raio.p)),
            child: Icon(alerta.tipo == TipoAlerta.vencendo || alerta.tipo == TipoAlerta.vencido ? Icons.event_busy_outlined : Icons.trending_down_rounded, color: cor, size: 20),
          ),
          const SizedBox(width: Espaco.m),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(nome, style: t.bodyMedium?.copyWith(fontWeight: FontWeight.w700), maxLines: 1, overflow: TextOverflow.ellipsis),
                Text(alerta.explicacao, style: t.bodySmall, maxLines: 2, overflow: TextOverflow.ellipsis),
              ],
            ),
          ),
          const SizedBox(width: Espaco.p),
          Etiqueta(alerta.tipo.rotulo, cor: cor),
        ],
      ),
    );
  }
}

String _quando(DateTime q, DateTime agora) {
  final d = agora.difference(q);
  final hm = '${q.hour.toString().padLeft(2, '0')}:${q.minute.toString().padLeft(2, '0')}';
  if (d.inMinutes < 1) return 'agora';
  if (d.inMinutes < 60) return 'há ${d.inMinutes} min';
  if (q.year == agora.year && q.month == agora.month && q.day == agora.day) return 'hoje, $hm';
  return '${Formato.data(q)} $hm';
}

class _CartaoMovimento extends StatelessWidget {
  const _CartaoMovimento({required this.movimento, required this.nome, required this.quantidade, required this.agora});
  final Movimento movimento;
  final String nome;
  final String quantidade;
  final DateTime agora;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final m = movimento;
    final cor = m.tipo.consome ? Cores.textoSuave : Cores.sucesso;
    return Superficie(
      padding: const EdgeInsets.symmetric(horizontal: Espaco.m, vertical: Espaco.m - 2),
      raio: Raio.m,
      child: Row(
        children: [
          Icon(m.tipo.icone, size: 20, color: cor),
          const SizedBox(width: Espaco.m),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(nome, style: t.bodyMedium?.copyWith(fontWeight: FontWeight.w600), maxLines: 1, overflow: TextOverflow.ellipsis),
                Text('${m.tipo.rotulo} · ${m.quem} · ${_quando(m.quando, agora)}', style: t.bodySmall, maxLines: 1, overflow: TextOverflow.ellipsis),
              ],
            ),
          ),
          Text('${m.tipo.consome ? '−' : '+'}$quantidade', style: t.bodyMedium?.copyWith(fontWeight: FontWeight.w700, color: cor)),
        ],
      ),
    );
  }
}
