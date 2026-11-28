import 'package:cadastros/cadastros.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:nucleo_ui/nucleo_ui.dart';

import '../dados/providers.dart';
import '../widgets/apoio.dart';
import '../widgets/mapa_galpao.dart';

/// Mapa do estoque: o galpão de cada local em 3D, com as estantes, os volumes
/// de cada posição e as operações (entrada, baixa, contagem, transferência)
/// feitas direto na posição. Dá para abrir em tela cheia.
class MapaEstoqueTela extends ConsumerStatefulWidget {
  const MapaEstoqueTela({super.key});

  static const passos = [
    PassoAjuda(titulo: 'Mapa do estoque', texto: 'O galpão de cada local, como ele é. Cada estante é um corredor; cada vão é uma posição (corredor e nível) com o item guardado ali.'),
    PassoAjuda(alvo: 'locais', titulo: 'Escolha o local', texto: 'Aparecem os locais que têm prateleiras. Os corredores e níveis vêm do cadastro de locais.'),
    PassoAjuda(
      alvo: 'mapa',
      titulo: 'Ande pelo galpão',
      texto: 'Arraste para girar, botão direito ou WASD para andar e a roda para aproximar. Os botões levam a câmera a cada corredor; "Precisa de atenção" vai no que está mais vazio; a busca acha o item. O raio-x mostra a situação de cada posição e o tour passa por tudo sozinho.',
    ),
    PassoAjuda(
      alvo: 'mapa',
      titulo: 'Opere pela posição',
      texto: 'Clique numa posição: o cartão mostra a situação e os botões Entrada, Baixa, Contagem e Transferir. A contagem compara com o sistema e lança a diferença como ajuste.',
    ),
    PassoAjuda(
      alvo: 'mapa',
      titulo: 'Como ler a prateleira',
      texto: 'A quantidade de volumes é um padrão, não a quantidade real: 5 tudo certo, 3 diminuindo, 2 atenção, 1 acabando e vazia é que acabou. A etiqueta da viga tem o número do item e a cor; a bolinha que flutua pede atenção.',
    ),
  ];

  @override
  ConsumerState<MapaEstoqueTela> createState() => _MapaEstoqueTelaState();
}

class _MapaEstoqueTelaState extends ConsumerState<MapaEstoqueTela> {
  String? _local;
  bool _grade = false;

  /// O galpão ocupando a tela toda, com os mesmos dados ao vivo.
  void _telaCheia(LocalEstoque local) => Navigator.of(context).push(
    MaterialPageRoute<void>(
      fullscreenDialog: true,
      builder: (ctx) => Scaffold(
        backgroundColor: Cores.fundo,
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(Espaco.m),
            child: LayoutBuilder(
              builder: (ctx, c) => SingleChildScrollView(
                child: MapaGalpao(local: local, altura: (c.maxHeight - 120).clamp(420, 4000).toDouble(), telaCheia: true),
              ),
            ),
          ),
        ),
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final cad = ref.watch(cadastrosProvider);
    final motor = ref.watch(motorProvider);
    final enderecos = ref.watch(enderecosProvider);
    final comPrateleira = [
      for (final l in cad.locaisAtivos)
        if (l.temPrateleiras) l,
    ];
    if (comPrateleira.isEmpty) {
      return TelaPadrao(
        titulo: 'Mapa do estoque',
        passos: MapaEstoqueTela.passos,
        filhos: [
          const EstadoVazio(titulo: 'Nenhum local com prateleiras', texto: 'Cadastre os corredores e níveis em Locais e prateleiras.', icone: Icons.shelves),
          Center(
            child: FilledButton(onPressed: () => context.go('/estoque/locais'), child: const Text('Ir para Locais')),
          ),
        ],
      );
    }
    final local = comPrateleira.firstWhere((l) => l.codigo == _local, orElse: () => comPrateleira.first);
    final ocupadas = enderecos.values.where((e) => e.local == local.codigo).length;

    final fora = <(String, String), double>{};
    for (final s in motor.saldos.where((s) => !(cad.local(s.local)?.temPrateleiras ?? false))) {
      fora[(s.local, s.item)] = (fora[(s.local, s.item)] ?? 0) + s.quantidade;
    }

    return TelaPadrao(
      titulo: 'Mapa do estoque',
      subtitulo: 'O galpão em 3D: veja, procure e opere em cada posição',
      passos: MapaEstoqueTela.passos,
      filhos: [
        AlvoAjuda(
          id: 'locais',
          child: SeletorCapsulaFluida<String>(
            valorSelecionado: local.codigo,
            proporcional: true,
            itens: [
              for (final l in comPrateleira)
                ItemCapsula(valor: l.codigo, rotulo: l.nome, icone: l.tipo.icone, badge: '${enderecos.values.where((e) => e.local == l.codigo).length}/${l.enderecos.length}'),
            ],
            aoMudar: (v) => setState(() => _local = v),
          ),
        ),
        AlvoAjuda(
          id: 'mapa',
          child: Secao(
            titulo: local.nome,
            acao: Wrap(
              spacing: Espaco.p,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                IconButton(
                  tooltip: _grade ? 'Ver em 3D' : 'Ver em grade',
                  onPressed: () => setState(() => _grade = !_grade),
                  icon: Icon(_grade ? Icons.view_in_ar_rounded : Icons.grid_view_rounded, size: 20),
                ),
                OutlinedButton.icon(onPressed: () => context.go('/estoque/locais'), icon: const Icon(Icons.edit_location_alt_outlined, size: 18), label: const Text('Editar prateleiras')),
              ],
            ),
            subtitulo:
                '${Formato.plural(local.corredores.length, 'corredor', 'corredores')} · ${Formato.plural(local.niveis, 'nível', 'níveis')} · $ocupadas de ${local.enderecos.length} posições ocupadas',
            child: MapaGalpao(local: local, grade: _grade, aoTelaCheia: () => _telaCheia(local)),
          ),
        ),
        if (fora.isNotEmpty)
          Secao(
            titulo: 'Nos locais sem prateleira',
            subtitulo: 'Salas, pontos de consumo e veículos',
            child: Wrap(
              spacing: Espaco.p,
              runSpacing: Espaco.p,
              children: [
                for (final e in fora.entries) Etiqueta('${nomeLocal(cad, e.key.$1)}: ${quantidadeItem(cad, e.key.$2, e.value)}', icone: cad.local(e.key.$1)?.tipo.icone, cor: Cores.textoSuave),
              ],
            ),
          ),
      ],
    );
  }
}
