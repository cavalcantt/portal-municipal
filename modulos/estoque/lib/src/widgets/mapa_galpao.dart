import 'package:cadastros/cadastros.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nucleo/nucleo.dart';
import 'package:nucleo_ui/nucleo_ui.dart';

import '../dados/providers.dart';
import '../dominio/enderecos.dart';
import '../dominio/motor.dart';
import 'apoio.dart';
import 'dica_posicao.dart';
import 'ficha_item.dart';
import 'formularios.dart';

/// O mapa de um local: o galpão 3D (ou a grade) com as operações em cada
/// posição: entrada, baixa, contagem e transferência, sem sair do mapa.
/// Lê os dados sozinho, então serve igual na tela e na tela cheia.
class MapaGalpao extends ConsumerWidget {
  const MapaGalpao({super.key, required this.local, this.grade = false, this.altura = 620, this.telaCheia = false, this.aoTelaCheia, this.compacto = false, this.tituloPainel, this.extrasPainel});

  final LocalEstoque local;

  /// Celular: o 3D sem a barra de ferramentas (ver [Galpao3D.compacto]).
  final bool compacto;

  /// No celular, o que a tela acrescenta ao painel do galpão.
  final String? tituloPainel;
  final Widget? extrasPainel;
  final bool grade;
  final double altura;
  final bool telaCheia;
  final VoidCallback? aoTelaCheia;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cad = ref.watch(cadastrosProvider);
    final porEndereco = ref.watch(enderecosProvider).porEndereco(local.codigo);
    final normal = grade ? Color.lerp(Cores.superficie, Theme.of(context).colorScheme.primary, .35)! : Cores.sucesso;
    final celula = celulasDoLocal(context, ref, local, grade: grade);

    if (grade) {
      return MapaCalor(
        linhas: [for (var n = local.niveis; n >= 1; n--) 'Nível $n'],
        colunas: [for (final c in local.corredores) 'Corredor $c'],
        celula: (linha, c) => celula(local.niveis - 1 - linha, c),
        alturaCelula: 52,
        legenda: [(cor: Cores.perigo, texto: 'Acabou ou acabando'), (cor: Cores.alerta, texto: 'Atenção'), (cor: normal, texto: 'Normal'), (cor: Cores.fundo, texto: 'Livre')],
      );
    }
    return Galpao3D(
      key: ValueKey('${local.codigo}$telaCheia'),
      corredores: [for (final c in local.corredores) 'Corredor $c'],
      temas: [for (final c in local.corredores) temaDoCorredor(cad, porEndereco, c)],
      niveis: local.niveis,
      celula: (c, n) => celula(n, c),
      altura: altura,
      telaCheia: telaCheia,
      aoTelaCheia: aoTelaCheia,
      compacto: compacto,
      tituloPainel: tituloPainel,
      extrasPainel: extrasPainel,
      aoMover: (codigo, c, n) {
        final destino = '${local.corredores[c]}-${n + 1}';
        ref.read(enderecosProvider.notifier).definir(codigo, local.codigo, destino);
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Nº $codigo foi para a posição $destino.')));
      },
    );
  }
}

/// A célula de cada posição do [local] (nível 0 = o de baixo): cor pela
/// situação, os volumes, o cartão e as operações. O 3D, a grade e o galpão
/// isométrico do celular usam a mesma.
CelulaMapa Function(int nivel, int corredor) celulasDoLocal(BuildContext context, WidgetRef ref, LocalEstoque local, {bool grade = false}) {
    final cad = ref.watch(cadastrosProvider);
    final motor = ref.watch(motorProvider);
    final enderecos = ref.watch(enderecosProvider);
    final alertas = ref.watch(alertasProvider);
    final hoje = ref.watch(hojeProvider);
    final regra = ref.watch(configuracaoProvider).regraVolumes;
    final porEndereco = enderecos.porEndereco(local.codigo);
    final validade = {
      for (final a in alertas)
        if (a.tipo == TipoAlerta.vencendo || a.tipo == TipoAlerta.vencido) a.item: a,
    };
    final normal = grade ? Color.lerp(Cores.superficie, Theme.of(context).colorScheme.primary, .35)! : Cores.sucesso;

    return (int nivel, int corredor) {
      final end = '${local.corredores[corredor]}-${nivel + 1}';
      final codigo = porEndereco[end];
      if (codigo == null) {
        return CelulaMapa(cor: Cores.fundo, sigla: grade ? end : null, vazia: true, dica: '$end livre · toque para guardar um item', aoTocar: () => guardarNaPosicao(context, ref, local, end));
      }
      final i = cad.item(codigo);
      final saldo = motor.saldoItem(codigo, local: local.codigo);
      if (i == null) {
        return CelulaMapa(cor: Cores.textoFraco, sigla: codigo, chave: codigo, dica: '$end · $codigo fora do cadastro');
      }
      final sit = SituacaoPosicao.de(saldo, i, regra);
      final venc = validade[codigo];
      return CelulaMapa(
        cor: sit.cor == Cores.sucesso ? normal : sit.cor,
        sigla: codigo,
        titulo: i.descricao,
        alerta: venc != null,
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
          embutido: !grade,
          regra: regra,
          dias: motor.coberturaDias(codigo, hoje: hoje),
          vencimento: venc == null ? null : '${venc.tipo.rotulo}: ${venc.explicacao}',
        ),
        dica: '$end · ${i.rotulo}\n${Formato.quantidade(saldo)} ${i.unidade} · ${sit.rotulo.toLowerCase()}',
        acoes: [
          (rotulo: 'Entrada', icone: Icons.south_west_rounded, principal: false, aoTocar: () => abrirEntrada(context, ref, item: codigo)),
          (rotulo: 'Baixa', icone: Icons.north_east_rounded, principal: true, aoTocar: () => abrirSaida(context, ref, item: codigo)),
          (rotulo: 'Contagem', icone: Icons.fact_check_outlined, principal: false, aoTocar: () => contarPosicao(context, ref, local, end, i)),
          (rotulo: 'Transferir', icone: Icons.swap_horiz_rounded, principal: false, aoTocar: () => abrirTransferencia(context, ref, item: codigo)),
          (rotulo: 'Mais', icone: Icons.more_horiz_rounded, principal: false, aoTocar: () => abrirPosicao(context, ref, local, end, codigo, venc != null)),
        ],
        aoTocar: () => abrirPosicao(context, ref, local, end, codigo, venc != null),
      );
    };
}

/// O tema do corredor: a categoria que mais tem nele.
TemaCorredor? temaDoCorredor(Cadastros cad, Map<String, String> porEndereco, String corredor) {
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

/// Contagem da posição: a pessoa diz quantos tem; a diferença vira ajuste.
/// Com a contagem cega ligada, o saldo do sistema não aparece.
Future<void> contarPosicao(BuildContext context, WidgetRef ref, LocalEstoque local, String endereco, ItemCadastro item) {
  final cega = ref.read(configuracaoProvider).contagemCega;
  final saldo = ref.read(motorProvider).saldoItem(item.codigo, local: local.codigo);
  final contado = TextEditingController();
  return abrirFormularioSimples(
    context,
    titulo: 'Contagem da posição $endereco',
    subtitulo: 'Nº ${item.codigo} · ${item.descricao}',
    textoSalvar: 'Confirmar contagem',
    campos: (ctx, set) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          cega ? 'Conte o que tem na prateleira e digite. O sistema compara sozinho.' : 'No sistema: ${Formato.quantidade(saldo)} ${item.unidade}. Conte e digite o que tem.',
          style: Theme.of(ctx).textTheme.bodyMedium,
        ),
        const SizedBox(height: Espaco.g),
        TextField(
          controller: contado,
          autofocus: true,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: InputDecoration(labelText: 'Quantos tem aqui', suffixText: item.unidade),
        ),
      ],
    ),
    salvar: () {
      final q = numero(contado.text);
      if (q == null || q < 0) return 'Digite quantos tem.';
      return tentar(() {
        final dif = ref.read(acoesEstoqueProvider).conferir(item: item.codigo, local: local.codigo, contado: q, motivo: 'Contagem no mapa 3D ($endereco)');
        final msg = dif == 0 ? 'Contagem certa: bate com o sistema.' : 'Diferença de ${Formato.quantidade(dif)} ${item.unidade} lançada como ajuste.';
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
      });
    },
  );
}

/// O que tem numa posição: o item, quanto há ali e o que dá para fazer.
void abrirPosicao(BuildContext context, WidgetRef ref, LocalEstoque local, String endereco, String codigo, bool vencendo) {
  final cad = ref.read(cadastrosProvider);
  final motor = ref.read(motorProvider);
  final item = cad.item(codigo);
  if (item == null) return;
  final aqui = motor.saldoItem(codigo, local: local.codigo);
  final total = motor.saldoItem(codigo);
  final sit = SituacaoPosicao.de(aqui, item, ref.read(configuracaoProvider).regraVolumes);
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
                    EtiquetaAlerta(sit.rotulo, cor: sit.cor),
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
          // libera só a posição deste local: o item pode estar endereçado
          // em outro, e aquele endereço continua valendo
          ref.read(enderecosProvider.notifier).tirar(codigo, local: local.codigo);
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Posição $endereco liberada.')));
        }),
        child: const Text('Liberar posição'),
      ),
      OutlinedButton(
        onPressed: () => ir(ctx, () => abrirAjuste(context, ref, item: codigo)),
        child: const Text('Ajuste'),
      ),
      FilledButton(onPressed: () => ir(ctx, () => abrirFichaItem(context, ref, codigo)), child: const Text('Ver ficha')),
    ],
  );
}

/// Escolhe um item para guardar no endereço livre.
void guardarNaPosicao(BuildContext context, WidgetRef ref, LocalEstoque local, String endereco) {
  final cad = ref.read(cadastrosProvider);
  final ja = ref.read(enderecosProvider);
  // sem lugar neste local: ter endereço no almoxarifado não impede o item
  // de ganhar uma posição na sala de preparo
  final semLugar = [
    for (final i in cad.itens)
      if (i.ativo && ja.doItemNo(i.codigo, local.codigo) == null) i,
  ];
  mostrarModal<void>(
    context,
    titulo: 'Guardar em $endereco',
    subtitulo: '${local.nome} · escolha o item que fica nesta posição',
    conteudo: (ctx) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (semLugar.isEmpty) DicaSistema(texto: 'Todos os itens já têm posição em ${local.nome}. Para mudar um item de lugar, libere a posição dele primeiro.'),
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
