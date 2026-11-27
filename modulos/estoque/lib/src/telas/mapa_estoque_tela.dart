import 'package:cadastros/cadastros.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:nucleo/nucleo.dart';
import 'package:nucleo_ui/nucleo_ui.dart';

import '../dados/providers.dart';
import '../dominio/motor.dart';
import '../widgets/apoio.dart';
import '../widgets/dica_posicao.dart';
import '../widgets/ficha_item.dart';
import '../widgets/formularios.dart';

/// Mapa do estoque: as estantes de cada local em 3D (um corredor por estante,
/// níveis de baixo para cima) e uma caixa em cada posição ocupada, com a cor
/// da situação do item. Posição livre: toque para guardar um item nela.
class MapaEstoqueTela extends ConsumerStatefulWidget {
  const MapaEstoqueTela({super.key});

  static const passos = [
    PassoAjuda(titulo: 'Mapa do estoque', texto: 'As estantes de cada local, como estão no galpão. Cada caixa é um item guardado numa posição (corredor e nível).'),
    PassoAjuda(alvo: 'locais', titulo: 'Escolha o local', texto: 'Aparecem os locais que têm prateleiras. Os corredores e níveis vêm do cadastro de locais.'),
    PassoAjuda(
      alvo: 'mapa',
      titulo: 'Ande pelo galpão',
      texto: 'Arraste para girar, botão direito para andar e a roda do mouse para aproximar. Os botões de cima levam a câmera para cada corredor. "Precisa de atenção" vai direto no que está mais vazio.',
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

  @override
  Widget build(BuildContext context) {
    final cad = ref.watch(cadastrosProvider);
    final motor = ref.watch(motorProvider);
    final enderecos = ref.watch(enderecosProvider);
    final alertas = ref.watch(alertasProvider);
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
    final porEndereco = {
      for (final e in enderecos.entries)
        if (e.value.local == local.codigo) e.value.endereco: e.key,
    };
    final validade = {
      for (final a in alertas)
        if (a.tipo == TipoAlerta.vencendo || a.tipo == TipoAlerta.vencido) a.item: a,
    };
    final vencendo = validade.keys.toSet();
    final hoje = ref.watch(hojeProvider);
    final normal = _grade ? Color.lerp(Cores.superficie, Theme.of(context).colorScheme.primary, .35)! : Cores.sucesso;

    /// nivel 0 = o de baixo.
    CelulaMapa celula(int nivel, int corredor) {
      final end = '${local.corredores[corredor]}-${nivel + 1}';
      final codigo = porEndereco[end];
      if (codigo == null) {
        return CelulaMapa(cor: Cores.fundo, sigla: _grade ? end : null, vazia: true, dica: '$end livre · toque para guardar um item', aoTocar: () => _guardar(context, local, end));
      }
      final i = cad.item(codigo);
      final saldo = motor.saldoItem(codigo, local: local.codigo);
      if (i == null) {
        return CelulaMapa(cor: Cores.textoFraco, sigla: codigo, chave: codigo, dica: '$end · $codigo fora do cadastro');
      }
      final sit = SituacaoPosicao.de(saldo, i);
      final c = sit.cor == Cores.sucesso ? normal : sit.cor;
      final situacao = sit.rotulo.toLowerCase();
      final venc = validade[codigo];
      return CelulaMapa(
        cor: c,
        sigla: codigo,
        titulo: i.descricao,
        alerta: vencendo.contains(codigo),
        forma: i.formaNoMapa,
        icone: i.categoria.icone,
        chave: codigo,
        volumes: sit.volumes,
        selo: venc?.tipo == TipoAlerta.vencido
            ? Icons.schedule_rounded
            : sit.volumes <= 1
            ? Icons.priority_high_rounded
            : sit == SituacaoPosicao.atencao
            ? Icons.trending_down_rounded
            : venc != null
            ? Icons.schedule_rounded
            : null,
        cartao: DicaPosicao(
          item: i,
          endereco: end,
          saldo: saldo,
          situacao: sit,
          dias: motor.coberturaDias(codigo, hoje: hoje),
          vencimento: venc == null ? null : '${venc.tipo.rotulo}: ${venc.explicacao}',
        ),
        dica: '$end · ${i.rotulo}\n${Formato.quantidade(saldo)} ${i.unidade} · $situacao',
        aoTocar: () => _posicao(context, local, end, codigo, situacao, vencendo.contains(codigo)),
      );
    }

    final legenda = [
      (cor: Cores.perigo, texto: 'Sem saldo'),
      (cor: Cores.alerta, texto: 'Abaixo do mínimo'),
      (cor: normal, texto: _grade ? 'Normal' : 'Tudo certo'),
      (cor: Cores.fundo, texto: 'Livre'),
    ];

    final fora = <(String, String), double>{};
    for (final s in motor.saldos.where((s) => !(cad.local(s.local)?.temPrateleiras ?? false))) {
      fora[(s.local, s.item)] = (fora[(s.local, s.item)] ?? 0) + s.quantidade;
    }

    return TelaPadrao(
      titulo: 'Mapa do estoque',
      subtitulo: 'As estantes de cada local e o que tem em cada posição',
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
                '${Formato.plural(local.corredores.length, 'corredor', 'corredores')} · ${Formato.plural(local.niveis, 'nível', 'níveis')} · ${porEndereco.length} de ${local.enderecos.length} posições ocupadas',
            child: _grade
                ? MapaCalor(
                    linhas: [for (var n = local.niveis; n >= 1; n--) 'Nível $n'],
                    colunas: [for (final c in local.corredores) 'Corredor $c'],
                    celula: (linha, c) => celula(local.niveis - 1 - linha, c),
                    alturaCelula: 52,
                    legenda: legenda,
                  )
                : Galpao3D(
                    key: ValueKey(local.codigo),
                    corredores: [for (final c in local.corredores) 'Corredor $c'],
                    temas: [for (final c in local.corredores) _tema(cad, porEndereco, c)],
                    niveis: local.niveis,
                    celula: (c, n) => celula(n, c),
                    aoMover: (codigo, c, n) {
                      final destino = '${local.corredores[c]}-${n + 1}';
                      ref.read(enderecosProvider.notifier).definir(codigo, local.codigo, destino);
                      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Nº $codigo foi para a posição $destino.')));
                    },
                  ),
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

  /// O tema do corredor: a categoria que mais tem nele.
  TemaCorredor? _tema(Cadastros cad, Map<String, String> porEndereco, String corredor) {
    final conta = <CategoriaItem, int>{};
    for (final e in porEndereco.entries) {
      if (!e.key.startsWith('$corredor-')) continue;
      final cat = cad.item(e.value)?.categoria;
      if (cat != null) conta[cat] = (conta[cat] ?? 0) + 1;
    }
    if (conta.isEmpty) return null;
    final top = (conta.entries.toList()..sort((a, b) => b.value.compareTo(a.value))).first.key;
    return (texto: top.nome, icone: top.icone);
  }

  /// O que tem numa posição: o item, quanto há ali e o que dá para fazer.
  void _posicao(BuildContext context, LocalEstoque local, String endereco, String codigo, String situacao, bool vencendo) {
    final cad = ref.read(cadastrosProvider);
    final motor = ref.read(motorProvider);
    final item = cad.item(codigo);
    if (item == null) return;
    final aqui = motor.saldoItem(codigo, local: local.codigo);
    final total = motor.saldoItem(codigo);
    final cor = switch (situacao) {
      'sem saldo' => Cores.perigo,
      'abaixo do mínimo' => Cores.alerta,
      _ => Cores.sucesso,
    };
    final partes = endereco.split('-');
    void ir(BuildContext ctx, void Function() acao) {
      Navigator.pop(ctx);
      acao();
    }

    mostrarModal<void>(
      context,
      titulo: 'Posição $endereco',
      subtitulo: '${local.nome} · corredor ${partes.first}, nível ${partes.last}',
      conteudo: (ctx) {
        final t = Theme.of(ctx).textTheme;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                ImagemCategoria(item.categoria, tamanho: 64),
                const SizedBox(width: Espaco.g),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Nº ${item.codigo} · ${item.categoria.nome}', style: t.bodySmall),
                      Text(item.descricao, style: t.titleMedium),
                      const SizedBox(height: Espaco.p),
                      EtiquetaAlerta(situacao, cor: cor),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: Espaco.g),
            Row(
              children: [
                Expanded(child: _Numero('Nesta posição', '${Formato.quantidade(aqui)} ${item.unidade}')),
                const SizedBox(width: Espaco.p),
                Expanded(child: _Numero('No estoque todo', '${Formato.quantidade(total)} ${item.unidade}')),
                const SizedBox(width: Espaco.p),
                Expanded(child: _Numero('Mínimo', '${Formato.quantidade(item.minimo)} ${item.unidade}')),
              ],
            ),
            if (vencendo) ...[const SizedBox(height: Espaco.g), const DicaSistema(texto: 'Tem lote vencendo nesta posição. Use esse primeiro.')],
          ],
        );
      },
      acoes: (ctx) => [
        TextButton(
          onPressed: () => ir(ctx, () {
            ref.read(enderecosProvider.notifier).tirar(codigo);
            ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Posição $endereco liberada.')));
          }),
          child: const Text('Liberar posição'),
        ),
        OutlinedButton(onPressed: () => ir(ctx, () => abrirFichaItem(context, ref, codigo)), child: const Text('Ver ficha')),
        FilledButton.icon(
          onPressed: () => ir(ctx, () => abrirSaida(context, ref, item: codigo)),
          icon: const Icon(Icons.north_east_rounded, size: 18),
          label: const Text('Saída'),
        ),
      ],
    );
  }

  /// Escolhe um item para guardar no endereço livre.
  void _guardar(BuildContext context, LocalEstoque local, String endereco) {
    final cad = ref.read(cadastrosProvider);
    final ja = ref.read(enderecosProvider);
    final semLugar = [
      for (final i in cad.itens)
        if (i.ativo && !ja.containsKey(i.codigo)) i,
    ];
    mostrarModal<void>(
      context,
      titulo: 'Guardar em $endereco',
      subtitulo: '${local.nome} · escolha o item que fica nesta posição',
      conteudo: (ctx) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (semLugar.isEmpty) const DicaSistema(texto: 'Todos os itens já têm endereço. Para mudar um item de lugar, libere a posição dele primeiro.'),
          for (final i in semLugar)
            Padding(
              padding: const EdgeInsets.only(bottom: Espaco.p),
              child: OpcaoLista(
                titulo: i.rotulo,
                subtitulo: i.categoria.nome,
                onTap: () {
                  ref.read(enderecosProvider.notifier).definir(i.codigo, local.codigo, endereco);
                  Navigator.pop(ctx);
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('${i.codigo} guardado em $endereco.')));
                },
              ),
            ),
        ],
      ),
    );
  }
}

class _Numero extends StatelessWidget {
  const _Numero(this.rotulo, this.valor);
  final String rotulo;
  final String valor;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.all(Espaco.m),
      decoration: BoxDecoration(color: Cores.fundo, borderRadius: BorderRadius.circular(Raio.m)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(rotulo, style: t.bodySmall),
          Text(valor, style: t.titleMedium),
        ],
      ),
    );
  }
}
