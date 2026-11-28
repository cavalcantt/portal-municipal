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
const telasNoCelular = {
  '/estoque',
  '/estoque/mapa',
  '/estoque/atendimentos',
  '/estoque/leitor',
  '/estoque/itens',
  '/estoque/movimentacoes',
  '/estoque/validade',
  '/estoque/inventario',
  '/compras',
};

/// Moldura do celular: barra de cima com o logo e os avisos, a tela no meio
/// e a barra de navegação embaixo (Início, Mapa 3D, Lançar, Serviço, Mais).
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

    final destinos = <_Destino>[
      if (pode('/estoque')) const _Destino('Início', Icons.home_outlined, Icons.home_rounded, caminho: '/estoque'),
      if (pode('/estoque/mapa')) const _Destino('Mapa 3D', Icons.view_in_ar_outlined, Icons.view_in_ar_rounded, caminho: '/estoque/mapa'),
      if (pode('/estoque/movimentacoes') || pode('/estoque/leitor')) const _Destino('Lançar', Icons.add_rounded, Icons.add_rounded, lancar: true),
      if (pode('/estoque/atendimentos')) const _Destino('Serviço', Icons.assignment_turned_in_outlined, Icons.assignment_turned_in_rounded, caminho: '/estoque/atendimentos'),
      const _Destino('Mais', Icons.menu_rounded, Icons.menu_rounded, mais: true),
    ];
    var atual = destinos.indexWhere((d) => d.caminho != null && d.caminho == caminho);
    if (atual < 0) atual = destinos.indexWhere((d) => d.mais);

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Cores.superficie,
        surfaceTintColor: Colors.transparent,
        titleSpacing: Espaco.g,
        title: Row(
          children: [
            MarcaEmpresa(nome: org.nome, logo: org.logo, asset: org.brasao, altura: 36, largura: org.temMarca ? 64 : 36),
            const SizedBox(width: Espaco.m),
            Expanded(
              child: Text(org.nomeCompleto, style: Theme.of(context).textTheme.titleMedium, overflow: TextOverflow.ellipsis),
            ),
          ],
        ),
        actions: const [SinoAvisos(), SizedBox(width: Espaco.p)],
        shape: const Border(bottom: BorderSide(color: Cores.borda)),
      ),
      body: child,
      bottomNavigationBar: NavigationBar(
        selectedIndex: atual,
        backgroundColor: Cores.superficie,
        surfaceTintColor: Colors.transparent,
        height: 68,
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        onDestinationSelected: (i) {
          final d = destinos[i];
          if (d.lancar) return _abrirLancar(context, ref, pode);
          if (d.mais) return _abrirMais(context, ref, telas, pode);
          context.go(d.caminho!);
        },
        destinations: [
          for (final d in destinos)
            d.lancar
                ? NavigationDestination(icon: _BotaoLancar(), label: d.rotulo, tooltip: 'Lançar entrada, saída ou ler placa')
                : NavigationDestination(icon: Icon(d.icone), selectedIcon: Icon(d.iconeAtivo), label: d.rotulo),
        ],
      ),
    );
  }

  /// Lançar: as execuções do dia a dia, cada uma em um toque.
  void _abrirLancar(BuildContext context, WidgetRef ref, bool Function(String) pode) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      backgroundColor: Cores.superficie,
      builder: (ctx) {
        void ir(VoidCallback f) {
          Navigator.pop(ctx);
          f();
        }

        final opcoes = <(String, String, IconData, VoidCallback)>[
          if (pode('/estoque/movimentacoes')) ...[
            ('Entrada', 'Chegou material', Icons.south_west_rounded, () => abrirEntrada(context, ref)),
            ('Saída', 'Tirou do estoque', Icons.north_east_rounded, () => abrirSaida(context, ref)),
            ('Transferência', 'De um local para outro', Icons.swap_horiz_rounded, () => abrirTransferencia(context, ref)),
            ('Ajuste', 'Contou e deu diferente', Icons.tune_rounded, () => abrirAjuste(context, ref)),
          ],
          if (pode('/estoque/leitor')) ('Ler placa ou código', 'NFC, QR ou foto do rótulo', Icons.qr_code_scanner_rounded, () => context.go('/estoque/leitor')),
          if (pode('/estoque/atendimentos')) ('Baixa por serviço', 'O kit inteiro de uma vez', Icons.assignment_turned_in_outlined, () => context.go('/estoque/atendimentos')),
        ];
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(Espaco.g, 0, Espaco.g, Espaco.g),
            child: GridView.count(
              shrinkWrap: true,
              crossAxisCount: 2,
              mainAxisSpacing: Espaco.m,
              crossAxisSpacing: Espaco.m,
              childAspectRatio: 1.45,
              physics: const NeverScrollableScrollPhysics(),
              children: [for (final o in opcoes) _OpcaoLancar(titulo: o.$1, texto: o.$2, icone: o.$3, aoTocar: () => ir(o.$4))],
            ),
          ),
        );
      },
    );
  }

  /// Mais: as outras telas que funcionam no celular e o perfil.
  void _abrirMais(BuildContext context, WidgetRef ref, Map<String, TelaModulo> telas, bool Function(String) pode) {
    final u = ref.read(usuarioProvider);
    final naBarra = {'/estoque', '/estoque/mapa', '/estoque/atendimentos'};
    final lista = [
      for (final c in telasNoCelular)
        if (!naBarra.contains(c) && pode(c)) telas[c]!,
    ];
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      backgroundColor: Cores.superficie,
      builder: (ctx) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.fromLTRB(Espaco.m, 0, Espaco.m, Espaco.m),
          children: [
            for (final t in lista)
              ListTile(
                leading: Icon(t.icone),
                title: Text(t.titulo),
                subtitle: t.descricao == null ? null : Text(t.descricao!),
                trailing: const Icon(Icons.chevron_right_rounded),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(Raio.m)),
                onTap: () {
                  Navigator.pop(ctx);
                  context.go(t.caminho);
                },
              ),
            const Divider(height: Espaco.xg),
            if (u != null)
              ListTile(
                leading: CircleAvatar(radius: 18, child: Text(u.iniciais, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800))),
                title: Text(u.nome),
                subtitle: Text(u.unidade ?? u.cargo.rotulo),
                trailing: TextButton.icon(
                  onPressed: () {
                    Navigator.pop(ctx);
                    ref.read(usuarioProvider.notifier).sair();
                  },
                  icon: const Icon(Icons.logout_rounded, size: 18),
                  label: const Text('Sair'),
                ),
              ),
            Padding(
              padding: const EdgeInsets.fromLTRB(Espaco.m, Espaco.p, Espaco.m, 0),
              child: Text('Cadastros, configurações e acessos ficam no computador.', style: Theme.of(ctx).textTheme.bodySmall),
            ),
          ],
        ),
      ),
    );
  }
}

class _Destino {
  const _Destino(this.rotulo, this.icone, this.iconeAtivo, {this.caminho, this.lancar = false, this.mais = false});
  final String rotulo;
  final IconData icone;
  final IconData iconeAtivo;
  final String? caminho;
  final bool lancar;
  final bool mais;
}

class _BotaoLancar extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final cor = Theme.of(context).colorScheme.primary;
    return Container(
      width: 48,
      height: 34,
      decoration: BoxDecoration(color: cor, borderRadius: BorderRadius.circular(12)),
      child: const Icon(Icons.add_rounded, color: Colors.white),
    );
  }
}

class _OpcaoLancar extends StatelessWidget {
  const _OpcaoLancar({required this.titulo, required this.texto, required this.icone, required this.aoTocar});
  final String titulo;
  final String texto;
  final IconData icone;
  final VoidCallback aoTocar;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final cor = Theme.of(context).colorScheme.primary;
    return Superficie(
      padding: const EdgeInsets.all(Espaco.m),
      raio: Raio.m,
      onTap: aoTocar,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Icon(icone, color: cor),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(titulo, style: t.bodyMedium?.copyWith(fontWeight: FontWeight.w700), maxLines: 1, overflow: TextOverflow.ellipsis),
              Text(texto, style: t.bodySmall, maxLines: 1, overflow: TextOverflow.ellipsis),
            ],
          ),
        ],
      ),
    );
  }
}
