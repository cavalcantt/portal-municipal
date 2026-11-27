import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:nucleo/nucleo.dart';
import 'package:nucleo_ui/nucleo_ui.dart';

import 'catalogo.dart';

/// Moldura do portal: menu lateral (ou gaveta no celular) com os módulos.
/// Módulos não contratados aparecem com cadeado, como vitrine.
class Casca extends ConsumerWidget {
  const Casca({super.key, required this.caminho, required this.child});
  final String caminho;
  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final largo = MediaQuery.sizeOf(context).width >= Quebra.celular;
    final menu = _Menu(caminho: caminho);
    if (largo) {
      return Scaffold(
        body: Row(
          children: [
            SizedBox(width: 276, child: menu),
            const VerticalDivider(width: 1),
            Expanded(child: child),
          ],
        ),
      );
    }
    final m = ref.watch(municipioProvider);
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Cores.superficie,
        surfaceTintColor: Colors.transparent,
        title: Text(m.nomeCompleto, style: Theme.of(context).textTheme.titleMedium),
        shape: const Border(bottom: BorderSide(color: Cores.borda)),
      ),
      drawer: Drawer(width: 300, child: menu),
      body: child,
    );
  }
}

class _Menu extends ConsumerWidget {
  const _Menu({required this.caminho});
  final String caminho;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final m = ref.watch(municipioProvider);
    final u = ref.watch(usuarioProvider);
    final t = Theme.of(context).textTheme;
    final cor = Theme.of(context).colorScheme.primary;
    final abertos = [
      for (final mod in catalogoModulos.values)
        if (m.contratou(mod.id) && (u?.podeAbrir(mod.id) ?? false)) mod,
    ];
    final bloqueados = [for (final id in ModuloId.values) if (!m.contratou(id)) id];

    void ir(String destino) {
      if (Scaffold.maybeOf(context)?.isDrawerOpen ?? false) Navigator.pop(context);
      context.go(destino);
    }

    return Material(
      color: Cores.superficie,
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(Espaco.g, Espaco.gg, Espaco.g, Espaco.g),
              child: Row(
                children: [
                  const Emblema3D(
                    assetNome: 'boas_vindas.png',
                    iconeFallback: Icons.account_balance_rounded,
                    tamanho: 42,
                    flutuar: false,
                  ),
                  const SizedBox(width: Espaco.m),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(m.nomeCompleto, style: t.titleMedium),
                        Text('Portal de gestão', style: t.bodySmall),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(horizontal: Espaco.m),
                children: [
                  for (final mod in abertos) ...[
                    _TituloModulo(mod.id),
                    _ItemMenu(tela: mod.inicio, ativo: caminho == mod.inicio.caminho, aoTocar: () => ir(mod.inicio.caminho)),
                    for (final g in mod.grupos) ...[
                      if (g.titulo != null)
                        Padding(
                          padding: const EdgeInsets.fromLTRB(Espaco.m, Espaco.m, Espaco.m, Espaco.xs),
                          child: Text(g.titulo!.toUpperCase(), style: t.bodySmall?.copyWith(fontSize: 11, fontWeight: FontWeight.w700, letterSpacing: .8, color: Cores.textoFraco)),
                        ),
                      for (final tela in g.telas)
                        if (u?.podeVer(tela) ?? false)
                          _ItemMenu(tela: tela, ativo: caminho.startsWith(tela.caminho), aoTocar: () => ir(tela.caminho)),
                    ],
                  ],
                  if (bloqueados.isNotEmpty) ...[
                    const Padding(padding: EdgeInsets.symmetric(vertical: Espaco.g), child: Divider()),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(Espaco.m, 0, Espaco.m, Espaco.xs),
                      child: Text('OUTROS MÓDULOS', style: t.bodySmall?.copyWith(fontSize: 11, fontWeight: FontWeight.w700, letterSpacing: .8, color: Cores.textoFraco)),
                    ),
                    for (final id in bloqueados)
                      ListTile(
                        dense: true,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(Raio.m)),
                        leading: Icon(id.icone, size: 20, color: Cores.textoFraco),
                        title: Text(id.nome, style: t.bodyMedium?.copyWith(color: Cores.textoSuave)),
                        trailing: const Icon(Icons.lock_outline_rounded, size: 16, color: Cores.textoFraco),
                        onTap: () => _mostrarModulo(context, id),
                      ),
                  ],
                ],
              ),
            ),
            if (u != null)
              Container(
                padding: const EdgeInsets.all(Espaco.g),
                decoration: const BoxDecoration(border: Border(top: BorderSide(color: Cores.borda))),
                child: Row(
                  children: [
                    CircleAvatar(radius: 17, backgroundColor: cor.withValues(alpha: .12), child: Text(u.iniciais, style: TextStyle(fontSize: 12, color: cor, fontWeight: FontWeight.w700))),
                    const SizedBox(width: Espaco.m),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(u.nome, style: t.bodyMedium?.copyWith(fontWeight: FontWeight.w600)),
                          Text(u.unidade ?? u.cargo.rotulo, style: t.bodySmall),
                        ],
                      ),
                    ),
                    IconButton(
                      tooltip: 'Sair',
                      onPressed: () => ref.read(usuarioProvider.notifier).sair(),
                      icon: const Icon(Icons.logout_rounded, size: 20),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  void _mostrarModulo(BuildContext context, ModuloId id) => mostrarModal<void>(
    context,
    titulo: id.nome,
    subtitulo: 'Módulo disponível para contratar',
    conteudo: (context) => Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(id.iconeAtivo, size: 56, color: Theme.of(context).colorScheme.primary),
        const SizedBox(height: Espaco.g),
        Text(descricaoModulos[id] ?? '', style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: Espaco.m),
        const DicaSistema(texto: 'Este módulo pode ser liberado no contrato da prefeitura. Ele entra no mesmo login e com os mesmos dados.'),
      ],
    ),
    acoes: (context) => [FilledButton(onPressed: () => Navigator.pop(context), child: const Text('Entendi'))],
  );
}

class _TituloModulo extends StatelessWidget {
  const _TituloModulo(this.id);
  final ModuloId id;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(Espaco.m, Espaco.p, Espaco.m, Espaco.p),
    child: Row(
      children: [
        if (id == ModuloId.educacao)
          Emblema3D(assetNome: 'modulo_educacao.png', iconeFallback: id.iconeAtivo, tamanho: 26, flutuar: false)
        else
          Icon(id.iconeAtivo, size: 18, color: Theme.of(context).colorScheme.primary),
        const SizedBox(width: Espaco.p),
        Text(id.nome, style: Theme.of(context).textTheme.titleMedium),
      ],
    ),
  );
}

class _ItemMenu extends StatelessWidget {
  const _ItemMenu({required this.tela, required this.ativo, required this.aoTocar});
  final TelaModulo tela;
  final bool ativo;
  final VoidCallback aoTocar;

  @override
  Widget build(BuildContext context) {
    final cor = Theme.of(context).colorScheme.primary;
    return Padding(
      padding: const EdgeInsets.only(bottom: 2),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        decoration: BoxDecoration(
          color: ativo ? cor.withValues(alpha: .09) : Colors.transparent,
          borderRadius: BorderRadius.circular(Raio.m),
        ),
        child: Material(
          color: Colors.transparent,
          child: ListTile(
            dense: true,
            selected: ativo,
            selectedTileColor: Colors.transparent,
            selectedColor: cor,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(Raio.m)),
            leading: Icon(tela.icone, size: 20),
            title: Text(tela.titulo, style: TextStyle(fontWeight: ativo ? FontWeight.w700 : FontWeight.w500, fontSize: 14)),
            trailing: ativo
                ? Container(width: 6, height: 6, decoration: BoxDecoration(color: cor, shape: BoxShape.circle))
                : null,
            onTap: aoTocar,
          ),
        ),
      ),
    );
  }
}
