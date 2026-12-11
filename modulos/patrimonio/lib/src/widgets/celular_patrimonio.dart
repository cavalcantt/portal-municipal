import 'package:cadastros/cadastros.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:nucleo/nucleo.dart';
import 'package:nucleo_ui/nucleo_ui.dart';

import '../dados/providers.dart';
import '../dominio/bem.dart';

/// Patrimônio no celular, no mesmo padrão do estoque. As regras são as da
/// web: conferir, transferir, manutenção e baixa passam pelo mesmo provider.

/// Lê a plaqueta com a câmera e abre a ficha do bem (ou avisa que não achou).
Future<void> lerPlaquetaEAbrir(BuildContext context, WidgetRef ref) async {
  final lido = await lerCodigoComCamera(context, titulo: 'Ler a plaqueta', subtitulo: 'Aponte para o QR da plaqueta do bem');
  if (lido == null || !context.mounted) return;
  final numero = RegrasPatrimonio.numeroDoTexto(lido);
  final bem = numero == null ? null : ref.read(bensProvider.notifier).bem(numero);
  if (bem == null) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(numero == null ? 'Esta plaqueta não é do patrimônio.' : '$numero não está no cadastro.')));
    return;
  }
  context.go('/patrimonio/bem?n=${bem.numero}');
}

/// Início do Patrimônio no celular.
class PainelPatrimonioCelular extends ConsumerWidget {
  const PainelPatrimonioCelular({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final hoje = ref.watch(hojeProvider);
    final u = ref.watch(usuarioProvider);
    final bens = ref.watch(bensProvider);
    final ativos = bens.where((b) => b.ativo).toList();
    final atual = ativos.fold(0.0, (s, b) => s + b.valorAtual(hoje));
    final compra = ativos.fold(0.0, (s, b) => s + b.valor);
    final semPlaqueta = ativos.where((b) => b.situacao == SituacaoBem.semPlaqueta).toList();
    final manutencao = ativos.where((b) => b.situacao == SituacaoBem.emManutencao).toList();
    final naoAchados = ativos.where((b) => b.naoEncontrado).toList();
    final conferir = ativos.where((b) => b.precisaConferir(hoje)).length;
    final cor = Theme.of(context).colorScheme.primary;
    final historico = [
      for (final b in bens)
        for (final m in b.historico) (bem: b, m: m),
    ]..sort((a, b) => b.m.quando.compareTo(a.m.quando));
    final atencao = <Widget>[
      for (final b in naoAchados)
        AlertaCelular(etiqueta: 'Não encontrado', cor: Cores.perigo, titulo: b.descricao, texto: '${b.numero} · ${b.lugar.filial} · ${b.lugar.sala}', aoTocar: () => context.go('/patrimonio/bem?n=${b.numero}')),
      for (final b in manutencao)
        AlertaCelular(etiqueta: 'Em manutenção', cor: Cores.alerta, titulo: b.descricao, texto: '${b.numero} · ${b.lugar.filial}', aoTocar: () => context.go('/patrimonio/bem?n=${b.numero}')),
      for (final b in semPlaqueta)
        AlertaCelular(etiqueta: 'Sem plaqueta', cor: Cores.info, titulo: b.descricao, texto: '${b.numero} · imprima e cole a plaqueta', aoTocar: () => context.go('/patrimonio/bem?n=${b.numero}')),
    ];
    return ListaCelular(
      filhos: [
        SaudacaoCelular(agora: hoje, nome: u?.nome ?? ''),
        DestaqueCelular(
          rotulo: 'Valor atual dos bens',
          valor: atual,
          formatar: Formato.moedaCurta,
          emblema: Icon(Icons.chair_rounded, size: 56, color: cor),
          aoTocar: () => context.go('/patrimonio/bens'),
          chips: [
            ChipCelular(texto: Formato.plural(ativos.length, 'bem ativo', 'bens ativos'), cor: cor),
            ChipCelular(texto: 'compra ${Formato.moedaCurta(compra)}', cor: Cores.textoSuave),
          ],
        ),
        ParCelular(
          a: MiniCelular(icone: Icons.fact_check_outlined, cor: conferir == 0 ? Cores.sucesso : Cores.alerta, valor: '$conferir', rotulo: 'Para conferir', aoTocar: () => context.go('/patrimonio/inventario')),
          b: MiniCelular(icone: Icons.build_outlined, cor: manutencao.isEmpty ? Cores.sucesso : Cores.alerta, valor: '${manutencao.length}', rotulo: 'Em manutenção', aoTocar: () => context.go('/patrimonio/bens')),
        ),
        ParCelular(
          a: MiniCelular(icone: Icons.qr_code_2_rounded, cor: semPlaqueta.isEmpty ? Cores.sucesso : Cores.info, valor: '${semPlaqueta.length}', rotulo: 'Sem plaqueta', aoTocar: () => context.go('/patrimonio/bens')),
          b: MiniCelular(icone: Icons.search_off_rounded, cor: naoAchados.isEmpty ? Cores.sucesso : Cores.perigo, valor: '${naoAchados.length}', rotulo: 'Não encontrados', aoTocar: () => context.go('/patrimonio/bens')),
        ),
        const SizedBox(height: 16),
        AcaoCelular(icone: Icons.qr_code_scanner_rounded, rotulo: 'Ler a plaqueta de um bem', aoTocar: () => lerPlaquetaEAbrir(context, ref)),
        CabecaCelular(titulo: 'Precisa de atenção', contagem: atencao.length),
        if (atencao.isEmpty)
          const CartaoCelular(
            child: Row(
              children: [
                BolhaCelular(icone: Icons.check_rounded, cor: Cores.sucesso),
                SizedBox(width: 14),
                Expanded(child: Text('Tudo certo: todos com plaqueta, nenhum sumido nem parado na manutenção.')),
              ],
            ),
          )
        else
          DeslizaCelular(filhos: atencao.take(8).toList()),
        CabecaCelular(titulo: 'Últimos movimentos', aoVer: () => context.go('/patrimonio/bens')),
        ListaLinhasCelular(
          vazio: 'Nenhum movimento ainda.',
          linhas: [
            for (final h in historico.take(6))
              LinhaCelular(
                icone: h.m.tipo.icone,
                cor: h.m.tipo == TipoMovimentoBem.naoEncontrado || h.m.tipo == TipoMovimentoBem.baixa ? Cores.perigo : cor,
                titulo: h.bem.descricao,
                detalhe: '${h.m.tipo.rotulo} · ${Formato.dataHora(h.m.quando)}',
                aoTocar: () => context.go('/patrimonio/bem?n=${h.bem.numero}'),
              ),
          ],
        ),
      ],
    );
  }
}

/// Inventário no celular: escolhe a filial, lê a plaqueta de cada bem com a
/// câmera e vê, num anel, quanto já foi conferido. O que sobrar vira "Não achei".
class InventarioBensCelular extends ConsumerStatefulWidget {
  const InventarioBensCelular({super.key});

  @override
  ConsumerState<InventarioBensCelular> createState() => _InventarioBensCelularState();
}

class _InventarioBensCelularState extends ConsumerState<InventarioBensCelular> {
  String? _filial;
  final _inicio = DateTime.now();

  void _conferir(String texto, List<Bem> daFilial) {
    final numero = RegrasPatrimonio.numeroDoTexto(texto);
    final bem = daFilial.where((b) => b.numero == numero).firstOrNull;
    final outro = ref.read(bensProvider).where((b) => b.numero == numero).firstOrNull;
    final msg = switch ((numero, bem, outro)) {
      (null, _, _) => 'Número não reconhecido.',
      (_, null, null) => '$numero não existe no cadastro.',
      (_, null, final Bem o) => '$numero está cadastrado em ${o.lugar.filial} · ${o.lugar.sala}. Transfira o bem se ele mudou de lugar.',
      (_, final Bem b, _) => () {
        ref.read(bensProvider.notifier).conferir(b.numero);
        return '${b.numero} conferido: ${b.descricao}.';
      }(),
    };
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  Future<void> _digitar(List<Bem> daFilial) async {
    var texto = '';
    final v = await mostrarCartaoAcao<String>(
      context,
      construir: (ctx) => ConteudoCartaoAcao(
        ilustracao: const Caixa3D(tamanho: 72),
        titulo: 'Digitar o número',
        texto: 'PAT-000012 ou só 12.',
        miolo: TextField(autofocus: true, onChanged: (v) => texto = v, onSubmitted: (v) => Navigator.pop(ctx, v), decoration: const InputDecoration(labelText: 'Número do bem')),
        principal: 'Conferir',
        aoPrincipal: () => Navigator.pop(ctx, texto),
        secundario: 'Cancelar',
      ),
    );
    if (v != null && v.trim().isNotEmpty) _conferir(v, daFilial);
  }

  @override
  Widget build(BuildContext context) {
    final grupo = ref.watch(empresasGrupoProvider);
    final filial = _filial ?? grupo.pontosApoio.first;
    final t = Theme.of(context).textTheme;
    final cor = Theme.of(context).colorScheme.primary;
    final daFilial = [
      for (final b in ref.watch(bensProvider))
        if (b.ativo && b.lugar.filial == filial) b,
    ];
    bool feito(Bem b) => b.conferidoEm != null && !b.conferidoEm!.isBefore(_inicio);
    final faltam = [
      for (final b in daFilial)
        if (!feito(b)) b,
    ]..sort((a, b) => a.lugar.sala.compareTo(b.lugar.sala));
    final feitos = daFilial.length - faltam.length;
    final frac = daFilial.isEmpty ? 0.0 : feitos / daFilial.length;
    return ListaCelular(
      filhos: [
        Text('Inventário', style: t.headlineMedium?.copyWith(fontWeight: FontWeight.w800, letterSpacing: -.6, fontSize: 32)),
        const SizedBox(height: 4),
        Text('Leia a plaqueta de cada bem da filial', style: t.bodyMedium?.copyWith(color: Cores.textoSuave)),
        const SizedBox(height: 16),
        SizedBox(
          height: 40,
          child: ListView(
            scrollDirection: Axis.horizontal,
            children: [
              for (final p in grupo.pontosApoio)
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(label: Text(p), selected: p == filial, onSelected: (_) => setState(() => _filial = p)),
                ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        CartaoCelular(
          child: Row(
            children: [
              SizedBox(
                width: 92,
                height: 92,
                child: TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0, end: frac),
                  duration: const Duration(milliseconds: 800),
                  curve: Curves.easeOutCubic,
                  builder: (_, v, _) => Stack(
                    fit: StackFit.expand,
                    children: [
                      CircularProgressIndicator(value: v, strokeWidth: 9, strokeCap: StrokeCap.round, color: frac >= 1 ? Cores.sucesso : cor, backgroundColor: Cores.fundo),
                      Center(child: Text('${(v * 100).round()}%', style: t.titleLarge?.copyWith(fontWeight: FontWeight.w800))),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 18),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('$feitos de ${daFilial.length}', style: t.headlineSmall?.copyWith(fontWeight: FontWeight.w800)),
                    Text('bens conferidos em $filial', style: t.bodySmall?.copyWith(fontSize: 13)),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        AcaoCelular(
          icone: Icons.qr_code_scanner_rounded,
          rotulo: 'Ler a plaqueta',
          aoTocar: () async {
            final lido = await lerCodigoComCamera(context, titulo: 'Ler a plaqueta', subtitulo: 'Aponte para o QR da plaqueta');
            if (lido != null && mounted) _conferir(lido, daFilial);
          },
        ),
        const SizedBox(height: 10),
        AcaoCelular(icone: Icons.keyboard_outlined, rotulo: 'Digitar o número', cheio: false, aoTocar: () => _digitar(daFilial)),
        CabecaCelular(titulo: 'Faltam conferir', contagem: faltam.length),
        ListaLinhasCelular(
          vazio: 'Tudo conferido nesta filial.',
          linhas: [
            for (final b in faltam.take(30))
              LinhaCelular(
                icone: b.categoria.icone,
                cor: b.naoEncontrado ? Cores.perigo : cor,
                titulo: b.descricao,
                detalhe: '${b.numero} · ${b.lugar.sala}',
                aoTocar: () => context.go('/patrimonio/bem?n=${b.numero}'),
                direita: TextButton(onPressed: () => ref.read(bensProvider.notifier).marcarNaoEncontrado(b.numero), child: const Text('Não achei')),
              ),
          ],
        ),
      ],
    );
  }
}

/// Bens no celular: busca e a lista em cartão, cada um abre a ficha.
class BensCelular extends ConsumerStatefulWidget {
  const BensCelular({super.key});

  @override
  ConsumerState<BensCelular> createState() => _BensCelularState();
}

class _BensCelularState extends ConsumerState<BensCelular> {
  String _busca = '';

  @override
  Widget build(BuildContext context) {
    final hoje = ref.watch(hojeProvider);
    final t = Theme.of(context).textTheme;
    final cor = Theme.of(context).colorScheme.primary;
    final q = RegrasCadastro.normalizar(_busca.trim());
    final lista = [
      for (final b in ref.watch(bensProvider))
        if (b.ativo && (q.isEmpty || RegrasCadastro.normalizar('${b.numero} ${b.descricao} ${b.lugar.filial} ${b.lugar.sala} ${b.lugar.responsavel}').contains(q))) b,
    ];
    return ListaCelular(
      filhos: [
        Text('Bens', style: t.headlineMedium?.copyWith(fontWeight: FontWeight.w800, letterSpacing: -.6, fontSize: 32)),
        const SizedBox(height: 12),
        TextField(
          onChanged: (v) => setState(() => _busca = v),
          decoration: InputDecoration(
            hintText: 'Número, nome, filial ou sala',
            prefixIcon: const Icon(Icons.search_rounded),
            suffixIcon: IconButton(tooltip: 'Ler a plaqueta', onPressed: () => lerPlaquetaEAbrir(context, ref), icon: const Icon(Icons.qr_code_scanner_rounded)),
          ),
        ),
        const SizedBox(height: 16),
        ListaLinhasCelular(
          vazio: 'Nenhum bem encontrado.',
          linhas: [
            for (final b in lista.take(40))
              LinhaCelular(
                icone: b.categoria.icone,
                cor: b.situacao == SituacaoBem.emManutencao || b.naoEncontrado ? Cores.alerta : cor,
                titulo: b.descricao,
                detalhe: '${b.numero} · ${b.lugar.filial} · ${b.situacao.rotulo}',
                direita: Text(Formato.moedaCurta(b.valorAtual(hoje)), style: const TextStyle(fontWeight: FontWeight.w800)),
                aoTocar: () => context.go('/patrimonio/bem?n=${b.numero}'),
              ),
          ],
        ),
      ],
    );
  }
}
