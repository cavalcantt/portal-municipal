import 'package:cadastros/cadastros.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nucleo_ui/nucleo_ui.dart';

import '../dados/providers.dart';
import 'mapa_galpao.dart';

/// Mapa no celular, no jeito dos apps de galpão: os números no topo
/// (ocupação e lançamentos de hoje), o galpão em isométrico com o corredor
/// escolhido em destaque e, embaixo, os corredores em cartões com a
/// ilustração 3D e a barra de posições ocupadas.
class MapaCelular extends ConsumerStatefulWidget {
  const MapaCelular({super.key, required this.locais, required this.local, required this.aoMudarLocal});
  final List<LocalEstoque> locais;
  final LocalEstoque local;
  final ValueChanged<String> aoMudarLocal;

  @override
  ConsumerState<MapaCelular> createState() => _MapaCelularState();
}

class _MapaCelularState extends ConsumerState<MapaCelular> {
  int? _corredor = 0;

  @override
  void didUpdateWidget(MapaCelular old) {
    super.didUpdateWidget(old);
    if (old.local.codigo != widget.local.codigo) _corredor = 0;
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final cor = Theme.of(context).colorScheme.primary;
    final local = widget.local;
    final cad = ref.watch(cadastrosProvider);
    final motor = ref.watch(motorProvider);
    final celula = celulasDoLocal(context, ref, local);
    final porEndereco = {
      for (final e in ref.watch(enderecosProvider).entries)
        if (e.value.local == local.codigo) e.value.endereco: e.key,
    };
    final total = local.corredores.length * local.niveis;
    int ocupadasNo(int c) => [for (var n = 0; n < local.niveis; n++) if (!celula(n, c).vazia) n].length;
    final ocupadas = [for (var c = 0; c < local.corredores.length; c++) ocupadasNo(c)].fold(0, (s, v) => s + v);
    final agora = DateTime.now();
    final hoje = motor.movimentos.where((m) => m.quando.year == agora.year && m.quando.month == agora.month && m.quando.day == agora.day).length;
    final atencao = [
      for (var c = 0; c < local.corredores.length; c++)
        for (var n = 0; n < local.niveis; n++)
          if (!celula(n, c).vazia && (celula(n, c).cor == Cores.perigo || celula(n, c).cor == Cores.alerta)) 1,
    ].length;
    const formas = [FormaCaixa3D.esteira, FormaCaixa3D.pilha, FormaCaixa3D.palete, FormaCaixa3D.caixa];

    return ListView(
      padding: const EdgeInsets.fromLTRB(Espaco.g, Espaco.p, Espaco.g, Espaco.gg),
      children: [
        Text(local.nome, style: t.headlineSmall?.copyWith(fontWeight: FontWeight.w800, letterSpacing: -.4)),
        Text('${Formato.plural(local.corredores.length, 'corredor', 'corredores')} · ${Formato.plural(local.niveis, 'nível', 'níveis')}', style: t.bodySmall),
        if (widget.locais.length > 1) ...[
          const SizedBox(height: Espaco.m),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                for (final l in widget.locais)
                  Padding(
                    padding: const EdgeInsets.only(right: Espaco.p),
                    child: ChoiceChip(label: Text(l.nome), avatar: Icon(l.tipo.icone, size: 16), selected: l.codigo == local.codigo, onSelected: (_) => widget.aoMudarLocal(l.codigo)),
                  ),
              ],
            ),
          ),
        ],
        const SizedBox(height: Espaco.g),
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: _Numero(icone: Icons.view_in_ar_rounded, rotulo: 'Ocupação', valor: Formato.porcento(total == 0 ? 0 : ocupadas / total, casas: 0), detalhe: '$ocupadas/$total posições'),
              ),
              const SizedBox(width: Espaco.m),
              Expanded(
                child: _Numero(icone: Icons.inventory_2_outlined, rotulo: 'Lançamentos', valor: Formato.inteiro(hoje), detalhe: 'hoje'),
              ),
            ],
          ),
        ),
        const SizedBox(height: Espaco.m),
        GalpaoIso(
          siglas: local.corredores,
          niveis: local.niveis,
          celula: (c, n) => celula(n, c),
          selecionado: _corredor,
          aoSelecionar: (c) => setState(() => _corredor = c),
          altura: 330,
        ),
        const SizedBox(height: Espaco.p),
        Wrap(
          spacing: Espaco.m,
          runSpacing: Espaco.xs,
          alignment: WrapAlignment.center,
          children: [
            _Legenda(cor: GalpaoIso.corCaixa(cor), texto: 'Ocupada'),
            const _Legenda(cor: Cores.borda, texto: 'Livre'),
            if (atencao > 0) const _Legenda(cor: Cores.alerta, texto: 'Atenção'),
            if (atencao > 0) const _Legenda(cor: Cores.perigo, texto: 'Acabando'),
          ],
        ),
        const SizedBox(height: Espaco.gg),
        Text('Corredores', style: t.titleLarge?.copyWith(fontWeight: FontWeight.w800)),
        const SizedBox(height: Espaco.m),
        Grade(
          maxColunas: 2,
          larguraMinima: 150,
          filhos: [
            for (var c = 0; c < local.corredores.length; c++)
              _CartaoCorredor(
                sigla: local.corredores[c],
                nome: temaDoCorredor(cad, porEndereco, local.corredores[c])?.texto ?? 'Corredor ${local.corredores[c]}',
                forma: formas[c % formas.length],
                ocupadas: ocupadasNo(c),
                total: local.niveis,
                selecionado: _corredor == c,
                aoTocar: () {
                  setState(() => _corredor = c);
                  _abrirCorredor(context, local, c, celula);
                },
              ),
          ],
        ),
      ],
    );
  }

  /// As posições do corredor, de cima para baixo. Tocar numa abre a operação.
  void _abrirCorredor(BuildContext context, LocalEstoque local, int c, CelulaMapa Function(int, int) celula) {
    final sigla = local.corredores[c];
    mostrarCartaoAcao<void>(
      context,
      construir: (ctx) {
        final t = Theme.of(ctx).textTheme;
        return ConteudoCartaoAcao(
          ilustracao: const Caixa3D(forma: FormaCaixa3D.palete, tamanho: 80),
          titulo: 'Corredor $sigla',
          texto: 'Toque numa posição para dar entrada, baixa ou contar.',
          // Material (e não Container): o toque da linha precisa aparecer
          miolo: Material(
            color: Cores.fundo,
            borderRadius: BorderRadius.circular(Raio.g),
            clipBehavior: Clip.antiAlias,
            child: Column(
              children: [
                for (var n = local.niveis - 1; n >= 0; n--) ...[
                  if (n < local.niveis - 1) const Divider(height: 1),
                  Builder(
                    builder: (_) {
                      final cel = celula(n, c);
                      return ListTile(
                        contentPadding: const EdgeInsets.symmetric(horizontal: Espaco.m),
                        leading: Container(
                          width: 44,
                          height: 32,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(color: Cores.superficie, borderRadius: BorderRadius.circular(Raio.p)),
                          child: Text('$sigla-${n + 1}', style: t.bodySmall?.copyWith(fontWeight: FontWeight.w800, color: Cores.texto)),
                        ),
                        title: Text(cel.vazia ? 'Livre' : cel.titulo ?? cel.sigla ?? '', style: t.bodyMedium?.copyWith(fontWeight: FontWeight.w600, color: cel.vazia ? Cores.textoSuave : Cores.texto)),
                        subtitle: Text(cel.vazia ? 'Toque para guardar um item' : cel.dica.split('\n').last),
                        trailing: cel.vazia ? const Icon(Icons.add_rounded) : Icon(Icons.circle, size: 10, color: cel.cor == Cores.sucesso ? Theme.of(ctx).colorScheme.primary : cel.cor),
                        onTap: () {
                          Navigator.pop(ctx);
                          cel.aoTocar?.call();
                        },
                      );
                    },
                  ),
                ],
              ],
            ),
          ),
          principal: 'Fechar',
          aoPrincipal: () => Navigator.pop(ctx),
        );
      },
    );
  }
}

class _Numero extends StatelessWidget {
  const _Numero({required this.icone, required this.rotulo, required this.valor, required this.detalhe});
  final IconData icone;
  final String rotulo;
  final String valor;
  final String detalhe;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final cor = Theme.of(context).colorScheme.primary;
    return Superficie(
      padding: const EdgeInsets.all(Espaco.m),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(color: cor.withValues(alpha: .08), shape: BoxShape.circle),
            child: Icon(icone, size: 19, color: cor),
          ),
          const SizedBox(width: Espaco.p + 2),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(rotulo, style: t.bodySmall),
                Text.rich(
                  TextSpan(
                    text: valor,
                    style: t.titleLarge?.copyWith(fontWeight: FontWeight.w800),
                    children: [TextSpan(text: '  $detalhe', style: t.bodySmall)],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Legenda extends StatelessWidget {
  const _Legenda({required this.cor, required this.texto});
  final Color cor;
  final String texto;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Container(
        width: 10,
        height: 10,
        decoration: BoxDecoration(color: cor, borderRadius: BorderRadius.circular(3)),
      ),
      const SizedBox(width: Espaco.xs),
      Text(texto, style: Theme.of(context).textTheme.bodySmall),
    ],
  );
}

class _CartaoCorredor extends StatelessWidget {
  const _CartaoCorredor({required this.sigla, required this.nome, required this.forma, required this.ocupadas, required this.total, required this.selecionado, required this.aoTocar});
  final String sigla;
  final String nome;
  final FormaCaixa3D forma;
  final int ocupadas;
  final int total;
  final bool selecionado;
  final VoidCallback aoTocar;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final cor = Theme.of(context).colorScheme.primary;
    return Semantics(
      button: true,
      selected: selecionado,
      label: 'Corredor $sigla, $nome, $ocupadas de $total posições ocupadas',
      child: Superficie(
        onTap: aoTocar,
        padding: const EdgeInsets.all(Espaco.m),
        child: ExcludeSemantics(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    width: 30,
                    height: 30,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(color: selecionado ? cor : cor.withValues(alpha: .10), shape: BoxShape.circle),
                    child: Text(sigla, style: TextStyle(fontWeight: FontWeight.w800, color: selecionado ? Colors.white : cor)),
                  ),
                  const Spacer(),
                  Caixa3D(forma: forma, tamanho: 64, cor: cor, sombra: false),
                ],
              ),
              const SizedBox(height: Espaco.p),
              Text(nome, style: t.bodyMedium?.copyWith(fontWeight: FontWeight.w700)),
              const SizedBox(height: Espaco.p),
              ClipRRect(
                borderRadius: BorderRadius.circular(Raio.total),
                child: LinearProgressIndicator(value: total == 0 ? 0 : ocupadas / total, minHeight: 5, color: cor, backgroundColor: cor.withValues(alpha: .12)),
              ),
              const SizedBox(height: Espaco.xs),
              Text('Posições ocupadas $ocupadas/$total', style: t.bodySmall?.copyWith(fontSize: 11.5)),
            ],
          ),
        ),
      ),
    );
  }
}
