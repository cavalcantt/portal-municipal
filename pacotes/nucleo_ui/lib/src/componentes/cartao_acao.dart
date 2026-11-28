import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../tema/tokens.dart';
import 'caixa_3d.dart';
import 'textos.dart';

/// Pop-up de ação rápida (confirmar uma quantidade, um envio, um código):
/// o fundo desfoca e um cartão branco sobe por cima. No celular fica preso
/// embaixo, com margem (alcance do polegar); no computador fica no meio.
///
/// Não é o painel de baixo do Material: é um pop-up, com o mesmo cartão em
/// todo tamanho de tela. Para formulários grandes, use a `mostrarModal`.
Future<T?> mostrarCartaoAcao<T>(BuildContext context, {required WidgetBuilder construir, bool fecharTocandoFora = true}) {
  return showGeneralDialog<T>(
    context: context,
    barrierDismissible: fecharTocandoFora,
    barrierLabel: 'Fechar',
    barrierColor: Colors.transparent,
    transitionDuration: const Duration(milliseconds: 300),
    pageBuilder: (ctx, _, _) => _CartaoAcao(construir: construir),
    transitionBuilder: (ctx, a, _, filho) {
      final c = CurvedAnimation(parent: a, curve: Curves.easeOutCubic, reverseCurve: Curves.easeInCubic);
      return Stack(
        children: [
          // desfoque do fundo, crescendo junto com a entrada
          Positioned.fill(
            child: IgnorePointer(
              child: AnimatedBuilder(
                animation: c,
                builder: (_, _) => BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 8 * c.value, sigmaY: 8 * c.value),
                  child: ColoredBox(color: Cores.fundo.withValues(alpha: .45 * c.value)),
                ),
              ),
            ),
          ),
          FadeTransition(
            opacity: c,
            child: SlideTransition(position: Tween(begin: const Offset(0, .12), end: Offset.zero).animate(c), child: filho),
          ),
        ],
      );
    },
  );
}

class _CartaoAcao extends StatelessWidget {
  const _CartaoAcao({required this.construir});
  final WidgetBuilder construir;

  @override
  Widget build(BuildContext context) {
    final mq = MediaQuery.of(context);
    final celular = mq.size.width < Quebra.celular;
    final cartao = ConstrainedBox(
      constraints: BoxConstraints(maxWidth: 440, maxHeight: mq.size.height - mq.viewInsets.bottom - mq.padding.top - Espaco.gg * 2),
      // a sombra fica por fora do cartão (por dentro ela acinzenta o branco)
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: Cores.superficie,
          borderRadius: BorderRadius.circular(Raio.xg),
          boxShadow: [BoxShadow(color: const Color(0xFF0F172A).withValues(alpha: .14), blurRadius: 40, offset: const Offset(0, 14))],
        ),
        child: Material(
          color: Cores.superficie,
          borderRadius: BorderRadius.circular(Raio.xg),
          clipBehavior: Clip.antiAlias,
          child: SingleChildScrollView(padding: const EdgeInsets.fromLTRB(Espaco.gg, Espaco.xg, Espaco.gg, Espaco.gg), child: Builder(builder: construir)),
        ),
      ),
    );
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(Espaco.m, Espaco.gg, Espaco.m, Espaco.m + mq.viewInsets.bottom),
        child: Align(alignment: celular ? Alignment.bottomCenter : Alignment.center, child: cartao),
      ),
    );
  }
}

/// Conteúdo padrão do [mostrarCartaoAcao]: ilustração, título, texto, o miolo
/// (contador, código, lista) e os botões embaixo, um cheio e um suave.
class ConteudoCartaoAcao extends StatelessWidget {
  const ConteudoCartaoAcao({
    super.key,
    required this.titulo,
    required this.principal,
    required this.aoPrincipal,
    this.texto,
    this.ilustracao,
    this.miolo,
    this.secundario,
    this.aoSecundario,
    this.corPrincipal,
  });

  final String titulo;
  final String? texto;

  /// Em cima do título (ex.: [Caixa3D]).
  final Widget? ilustracao;
  final Widget? miolo;
  final String principal;

  /// Nulo = botão desligado.
  final VoidCallback? aoPrincipal;
  final String? secundario;
  final VoidCallback? aoSecundario;
  final Color? corPrincipal;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final cor = corPrincipal ?? Theme.of(context).colorScheme.primary;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (ilustracao != null) ...[Center(child: ilustracao), const SizedBox(height: Espaco.m)],
        Text(titulo, textAlign: TextAlign.center, style: t.titleLarge?.copyWith(fontWeight: FontWeight.w800, height: 1.2)),
        if (texto != null) ...[const SizedBox(height: Espaco.p), Text(texto!, textAlign: TextAlign.center, style: t.bodyMedium?.copyWith(color: Cores.textoSuave))],
        if (miolo != null) ...[const SizedBox(height: Espaco.gg), miolo!],
        const SizedBox(height: Espaco.gg),
        FilledButton(
          onPressed: aoPrincipal,
          style: FilledButton.styleFrom(backgroundColor: cor, minimumSize: const Size.fromHeight(52), shape: const StadiumBorder()),
          child: Text(principal),
        ),
        if (secundario != null) ...[
          const SizedBox(height: Espaco.p + 2),
          TextButton(
            onPressed: aoSecundario ?? () => Navigator.of(context).maybePop(),
            style: TextButton.styleFrom(foregroundColor: cor, backgroundColor: cor.withValues(alpha: .08), minimumSize: const Size.fromHeight(52), shape: const StadiumBorder()),
            child: Text(secundario!),
          ),
        ],
      ],
    );
  }
}

/// Quantidade em casinhas, como um código: cada algarismo numa caixa, com
/// "menos" e "mais" dos lados e atalhos (+1, +5, +10). Tocar nas casinhas
/// abre o teclado numérico.
class QuantidadeEmCaixas extends StatefulWidget {
  const QuantidadeEmCaixas({super.key, required this.valor, required this.aoMudar, this.unidade, this.passo = 1, this.atalhos = const [1, 5, 10], this.maximo});
  final double valor;
  final ValueChanged<double> aoMudar;
  final String? unidade;
  final double passo;
  final List<int> atalhos;

  /// Quando há limite (ex.: o saldo da prateleira na saída).
  final double? maximo;

  @override
  State<QuantidadeEmCaixas> createState() => _QuantidadeEmCaixasState();
}

class _QuantidadeEmCaixasState extends State<QuantidadeEmCaixas> {
  final _foco = FocusNode();
  late final _texto = TextEditingController(text: _formatar(widget.valor));

  String _formatar(double v) => v == v.roundToDouble() ? v.toInt().toString() : Formato.quantidade(v);

  @override
  void didUpdateWidget(QuantidadeEmCaixas old) {
    super.didUpdateWidget(old);
    final novo = _formatar(widget.valor);
    if (!_foco.hasFocus && _texto.text != novo) _texto.text = novo;
  }

  @override
  void dispose() {
    _foco.dispose();
    _texto.dispose();
    super.dispose();
  }

  void _mudar(double v) {
    final limite = widget.maximo;
    final ajustado = (limite != null && v > limite ? limite : v).clamp(0, double.infinity).toDouble();
    _texto.text = _formatar(ajustado);
    widget.aoMudar(ajustado);
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final cor = Theme.of(context).colorScheme.primary;
    final algarismos = _texto.text.isEmpty ? '0' : _texto.text;
    final casas = algarismos.padLeft(3, ' ').split('');
    Widget redondo(IconData icone, String dica, VoidCallback? acao) => IconButton.filledTonal(
      tooltip: dica,
      onPressed: acao,
      style: IconButton.styleFrom(minimumSize: const Size(48, 48), backgroundColor: cor.withValues(alpha: .08), foregroundColor: cor),
      icon: Icon(icone),
    );
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            redondo(Icons.remove_rounded, 'Menos', widget.valor - widget.passo < 0 ? null : () => _mudar(widget.valor - widget.passo)),
            const SizedBox(width: Espaco.m),
            Flexible(
              child: Semantics(
                label: 'Quantidade ${Formato.quantidade(widget.valor)} ${widget.unidade ?? ''}',
                textField: true,
                child: GestureDetector(
                  onTap: () {
                    _foco.requestFocus();
                    _texto.selection = TextSelection(baseOffset: 0, extentOffset: _texto.text.length);
                  },
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      // campo invisível que recebe o teclado numérico
                      Opacity(
                        opacity: 0,
                        child: SizedBox(
                          width: 1,
                          height: 1,
                          child: TextField(
                            focusNode: _foco,
                            controller: _texto,
                            keyboardType: const TextInputType.numberWithOptions(decimal: true),
                            inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9,]')), LengthLimitingTextInputFormatter(6)],
                            onChanged: (v) {
                              setState(() {});
                              widget.aoMudar(double.tryParse(v.replaceAll(',', '.')) ?? 0);
                            },
                          ),
                        ),
                      ),
                      ListenableBuilder(
                        listenable: _foco,
                        builder: (_, _) => Wrap(
                          spacing: Espaco.p,
                          runSpacing: Espaco.p,
                          alignment: WrapAlignment.center,
                          children: [
                            for (final c in casas)
                              AnimatedContainer(
                                duration: const Duration(milliseconds: 160),
                                width: 46,
                                height: 54,
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  color: c == ' ' ? Cores.fundo : Cores.superficie,
                                  borderRadius: BorderRadius.circular(Raio.m),
                                  border: Border.all(color: _foco.hasFocus ? cor : Cores.borda, width: _foco.hasFocus ? 1.6 : 1),
                                ),
                                child: Text(c == ' ' ? '0' : c, style: t.headlineSmall?.copyWith(fontWeight: FontWeight.w700, color: c == ' ' ? Cores.textoFraco : Cores.texto)),
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(width: Espaco.m),
            redondo(Icons.add_rounded, 'Mais', widget.maximo != null && widget.valor + widget.passo > widget.maximo! ? null : () => _mudar(widget.valor + widget.passo)),
          ],
        ),
        const SizedBox(height: Espaco.m),
        Wrap(
          spacing: Espaco.p,
          runSpacing: Espaco.p,
          alignment: WrapAlignment.center,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            if (widget.unidade != null) Text(widget.unidade!, style: t.bodyMedium?.copyWith(color: Cores.textoSuave, fontWeight: FontWeight.w600)),
            for (final a in widget.atalhos)
              ActionChip(
                label: Text('+$a'),
                onPressed: () => _mudar(widget.valor + a),
                shape: const StadiumBorder(),
                side: BorderSide.none,
                backgroundColor: cor.withValues(alpha: .08),
                labelStyle: TextStyle(color: cor, fontWeight: FontWeight.w700),
              ),
          ],
        ),
      ],
    );
  }
}

/// Cartão de "deu certo" depois de uma ação: caixa 3D, título, o que foi
/// feito e dois botões (o próximo passo e voltar).
Future<void> mostrarSucessoCaixa(
  BuildContext context, {
  required String titulo,
  required String texto,
  String principal = 'Pronto',
  VoidCallback? aoPrincipal,
  String? secundario,
  VoidCallback? aoSecundario,
  FormaCaixa3D forma = FormaCaixa3D.caixa,
}) {
  return mostrarCartaoAcao<void>(
    context,
    construir: (ctx) => ConteudoCartaoAcao(
      ilustracao: Caixa3D(forma: forma, tamanho: 96),
      titulo: titulo,
      texto: texto,
      principal: principal,
      aoPrincipal: () {
        Navigator.pop(ctx);
        aoPrincipal?.call();
      },
      secundario: secundario,
      aoSecundario: secundario == null
          ? null
          : () {
              Navigator.pop(ctx);
              aoSecundario?.call();
            },
    ),
  );
}
