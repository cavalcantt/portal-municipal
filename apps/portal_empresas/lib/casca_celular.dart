import 'package:estoque/estoque.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:nucleo/nucleo.dart';
import 'package:nucleo_ui/nucleo_ui.dart';

import 'avisos.dart';
import 'catalogo.dart';

/// Telas que abrem no celular. As outras (cadastros, configurações, kits,
/// equipe e acessos, grades) ficam no computador; o link direto ainda abre.
const telasNoCelular = {'/estoque', '/estoque/mapa', '/estoque/atendimentos', '/estoque/leitor', '/estoque/itens', '/estoque/movimentacoes', '/estoque/validade', '/estoque/inventario', '/estoque/relatorios', '/compras'};

final _sombra = [BoxShadow(color: const Color(0xFF0F172A).withValues(alpha: .12), blurRadius: 28, offset: const Offset(0, 10))];

/// Moldura do celular no estilo dos apps: topo limpo (logo e avisos), a tela,
/// e embaixo uma barra flutuante em pílula com o botão redondo da IA ao
/// lado, que abre o "Pergunte ao estoque".
class CascaCelular extends ConsumerWidget {
  const CascaCelular({super.key, required this.caminho, required this.child});
  final String caminho;
  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final org = ref.watch(organizacaoProvider);
    final u = ref.watch(usuarioProvider);
    final telas = {
      for (final m in catalogoModulos.values)
        if (org.contratou(m.id))
          for (final t in m.todasAsTelas) t.caminho: t,
    };
    bool pode(String c) => telas[c] != null && (u?.podeVer(telas[c]!) ?? false);

    // quem opera o galpão tem a barra do dia a dia; quem acompanha tem o mapa
    // e os serviços
    final operacao = perfilDoCargo(u?.cargo) == PerfilCelular.operacao;
    final destinos = <_Destino>[
      if (pode('/estoque')) const _Destino('Início', Icons.home_outlined, Icons.home_rounded, caminho: '/estoque'),
      if (operacao) ...[
        if (pode('/estoque/itens')) const _Destino('Materiais', Icons.inventory_2_outlined, Icons.inventory_2_rounded, caminho: '/estoque/itens'),
        if (pode('/estoque/movimentacoes')) const _Destino('Lançar', Icons.swap_vert_rounded, Icons.swap_vert_rounded, caminho: '/estoque/movimentacoes'),
        if (pode('/estoque/validade')) const _Destino('Validade', Icons.event_available_outlined, Icons.event_available_rounded, caminho: '/estoque/validade'),
      ] else ...[
        if (pode('/estoque/mapa')) const _Destino('Mapa 3D', Icons.view_in_ar_outlined, Icons.view_in_ar_rounded, caminho: '/estoque/mapa'),
        if (pode('/estoque/relatorios')) const _Destino('Relatórios', Icons.summarize_outlined, Icons.summarize_rounded, caminho: '/estoque/relatorios'),
      ],
      const _Destino('Mais', Icons.grid_view_outlined, Icons.grid_view_rounded),
    ];
    final atual = destinos.indexWhere((d) => d.caminho == caminho);

    final cor = Theme.of(context).colorScheme.primary;
    return Scaffold(
      backgroundColor: Cores.fundo,
      body: DecoratedBox(
        // leve tom da marca no topo, como nos apps
        decoration: BoxDecoration(
          gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, stops: const [0, .32], colors: [Color.lerp(Cores.fundo, cor, .08)!, Cores.fundo]),
        ),
        child: SafeArea(
          bottom: false,
          child: Stack(
            children: [
              Positioned.fill(
                child: Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 10, 12, 6),
                      child: Row(
                        children: [
                          MarcaEmpresa(nome: org.nome, logo: org.logo, asset: org.brasao, altura: 38, largura: org.temMarca ? 70 : 38),
                          const Spacer(),
                          const _Redondo(child: SinoAvisos()),
                        ],
                      ),
                    ),
                    Expanded(
                      child: Padding(padding: const EdgeInsets.only(bottom: 92), child: child),
                    ),
                  ],
                ),
              ),
              // véu para o conteúdo sumir suave atrás da barra
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                height: 110,
                child: IgnorePointer(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Cores.fundo.withValues(alpha: 0), Cores.fundo]),
                    ),
                  ),
                ),
              ),
              Positioned(
                left: 16,
                right: 16,
                bottom: 16 + MediaQuery.paddingOf(context).bottom,
                child: Row(
                  children: [
                    Expanded(
                      child: _Pilula(destinos: destinos, atual: atual, aoTocar: (d) => d.caminho == null ? _abrirMais(context, ref, telas, pode) : context.go(d.caminho!)),
                    ),
                    const SizedBox(width: 12),
                    Builder(builder: (ctx) => _BotaoIa(aoTocar: () => abrirAssistenteEstoque(ctx, ref))),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// "+": menu flutuante acima do botão com as execuções do dia a dia.
  void _abrirMais(BuildContext context, WidgetRef ref, Map<String, TelaModulo> telas, bool Function(String) pode) {
    final u = ref.read(usuarioProvider);
    final operacao = perfilDoCargo(u?.cargo) == PerfilCelular.operacao;
    final naBarra = operacao
        ? {'/estoque', '/estoque/itens', '/estoque/movimentacoes', '/estoque/validade'}
        : {'/estoque', '/estoque/mapa', '/estoque/relatorios'};
    // no celular quem opera só executa: cotação e cadastros ficam no computador
    const soNaGestao = {'/compras'};
    final lista = [
      for (final c in telasNoCelular)
        if (!naBarra.contains(c) && pode(c) && !(operacao && soNaGestao.contains(c))) telas[c]!,
    ];
    // modal padrão (no celular ocupa a tela): na web não existe painel de baixo
    mostrarModal<void>(
      context,
      titulo: 'Mais',
      subtitulo: 'As outras telas que funcionam no celular.',
      conteudo: (ctx) {
        final t = Theme.of(ctx).textTheme;
        final cor = Theme.of(ctx).colorScheme.primary;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (u != null) ...[
              Superficie(
                padding: const EdgeInsets.all(14),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 22,
                      child: Text(u.iniciais, style: const TextStyle(fontWeight: FontWeight.w800)),
                    ),
                    const SizedBox(width: Espaco.m),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(u.nome, style: t.bodyLarge?.copyWith(fontWeight: FontWeight.w700)),
                          Text(u.unidade ?? u.cargo.rotulo, style: t.bodySmall),
                        ],
                      ),
                    ),
                    TextButton(
                      onPressed: () {
                        Navigator.pop(ctx);
                        ref.read(usuarioProvider.notifier).sair();
                      },
                      child: const Text('Sair'),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: Espaco.m),
            ],
            Superficie(
              padding: EdgeInsets.zero,
              child: Material(
                type: MaterialType.transparency,
                borderRadius: BorderRadius.circular(Raio.g),
                clipBehavior: Clip.antiAlias,
                child: Column(
                  children: [
                    for (final (i, tela) in lista.indexed) ...[
                      if (i > 0) const Divider(height: 1, indent: 60),
                      ListTile(
                        contentPadding: const EdgeInsets.symmetric(horizontal: Espaco.g, vertical: 2),
                        leading: Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(color: cor.withValues(alpha: .08), borderRadius: BorderRadius.circular(Raio.p)),
                          child: Icon(tela.icone, size: 19, color: cor),
                        ),
                        title: Text(tela.titulo, style: const TextStyle(fontWeight: FontWeight.w600)),
                        subtitle: tela.descricao == null ? null : Text(tela.descricao!),
                        trailing: const Icon(Icons.chevron_right_rounded, color: Cores.textoFraco),
                        onTap: () {
                          Navigator.pop(ctx);
                          context.go(tela.caminho);
                        },
                      ),
                    ],
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(Espaco.p, Espaco.g, Espaco.p, 0),
              child: Text('Cadastros, configurações e acessos ficam no computador.', style: t.bodySmall, textAlign: TextAlign.center),
            ),
          ],
        );
      },
    );
  }
}

class _Destino {
  const _Destino(this.rotulo, this.icone, this.iconeAtivo, {this.caminho});
  final String rotulo;
  final IconData icone;
  final IconData iconeAtivo;
  final String? caminho;
}

class _Pilula extends StatelessWidget {
  const _Pilula({required this.destinos, required this.atual, required this.aoTocar});
  final List<_Destino> destinos;
  final int atual;
  final ValueChanged<_Destino> aoTocar;

  @override
  Widget build(BuildContext context) {
    final cor = Theme.of(context).colorScheme.primary;
    return Container(
      height: 66,
      padding: const EdgeInsets.all(5),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(32), boxShadow: _sombra),
      child: Row(
        children: [
          for (final (i, d) in destinos.indexed)
            Expanded(
              child: Semantics(
                button: true,
                selected: i == atual,
                label: d.rotulo,
                child: InkWell(
                  borderRadius: BorderRadius.circular(26),
                  onTap: () => aoTocar(d),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 220),
                    curve: Curves.easeOutCubic,
                    decoration: BoxDecoration(color: i == atual ? cor.withValues(alpha: .10) : Colors.transparent, borderRadius: BorderRadius.circular(26)),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(i == atual ? d.iconeAtivo : d.icone, size: 22, color: i == atual ? cor : Cores.textoSuave),
                        Text(
                          d.rotulo,
                          maxLines: 1,
                          style: TextStyle(fontSize: 11, height: 1.2, fontWeight: i == atual ? FontWeight.w700 : FontWeight.w500, color: i == atual ? cor : Cores.textoSuave),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _BotaoIa extends StatelessWidget {
  const _BotaoIa({required this.aoTocar});
  final VoidCallback aoTocar;

  @override
  Widget build(BuildContext context) {
    final cor = Theme.of(context).colorScheme.primary;
    return Tooltip(
      message: 'Pergunte ao estoque',
      child: DecoratedBox(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color.lerp(cor, Colors.white, .22)!, cor]),
          boxShadow: [BoxShadow(color: cor.withValues(alpha: .35), blurRadius: 20, offset: const Offset(0, 8))],
        ),
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: aoTocar,
            child: const SizedBox(width: 64, height: 64, child: Icon(Icons.auto_awesome_rounded, color: Colors.white, size: 28)),
          ),
        ),
      ),
    );
  }
}

class _Redondo extends StatelessWidget {
  const _Redondo({required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) => Container(
    decoration: BoxDecoration(
      color: Colors.white,
      shape: BoxShape.circle,
      boxShadow: [BoxShadow(color: const Color(0xFF0F172A).withValues(alpha: .06), blurRadius: 12)],
    ),
    child: child,
  );
}
