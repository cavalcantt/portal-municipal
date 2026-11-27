import 'package:flutter/material.dart';

import '../tema/tokens.dart';
import 'cartoes.dart';
import 'modal.dart';
import 'movimento.dart';

/// Nível de prioridade/risco do bloco "Leitura por IA" (referência Panacea).
enum NivelLeituraIA {
  baixo('Risco baixo', Cores.sucesso),
  medio('Atenção', Cores.alerta),
  alto('Ação prioritária', Cores.perigo),
  info('Análise da rede', Cores.primaria);

  const NivelLeituraIA(this.rotulo, this.cor);
  final String rotulo;
  final Color cor;
}

/// Bloco padrão "Leitura por IA": 2 a 3 frases curtas, etiqueta de nível e pontos-chave.
class BlocoLeituraIA extends StatelessWidget {
  const BlocoLeituraIA({
    super.key,
    this.titulo = 'Leitura por IA',
    required this.resumo,
    this.nivel = NivelLeituraIA.info,
    this.pontosChave = const [],
    this.acao,
  });

  final String titulo;
  final String resumo;
  final NivelLeituraIA nivel;
  final List<String> pontosChave;
  final Widget? acao;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(Raio.g),
        boxShadow: Sombras.leve,
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFF3F4FE), Cores.superficie],
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(Espaco.g + 2),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Theme.of(context).colorScheme.primary, Cores.inclusao],
                ),
                borderRadius: BorderRadius.circular(Raio.m),
                boxShadow: [
                  BoxShadow(
                    color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.28),
                    blurRadius: 10,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: const Icon(Icons.auto_awesome_rounded, color: Colors.white, size: 22),
            ),
            const SizedBox(width: Espaco.m),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: Espaco.p,
                    runSpacing: Espaco.xs,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(titulo, style: t.titleMedium),
                      Etiqueta(nivel.rotulo, cor: nivel == NivelLeituraIA.info ? Theme.of(context).colorScheme.primary : nivel.cor),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(resumo, style: t.bodyMedium),
                  if (pontosChave.isNotEmpty) ...[
                    const SizedBox(height: Espaco.p),
                    Wrap(
                      spacing: Espaco.p,
                      runSpacing: Espaco.p,
                      children: [
                        for (final p in pontosChave)
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                            decoration: BoxDecoration(
                              color: Color.lerp(Cores.superficie, Theme.of(context).colorScheme.primary, 0.09),
                              borderRadius: BorderRadius.circular(Raio.p),
                            ),
                            child: Text(p, style: t.bodySmall?.copyWith(color: Cores.texto, fontWeight: FontWeight.w600)),
                          ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
            if (acao != null) ...[const SizedBox(width: Espaco.m), acao!],
          ],
        ),
      ),
    );
  }
}

/// Estado de cada marco em [TrilhaEtapas].
enum SituacaoEtapa { concluida, atual, pendente, devolvida }

/// Marco individual da trilha de etapas (pipeline).
@immutable
class EtapaTrilha {
  const EtapaTrilha({
    required this.titulo,
    this.subtitulo,
    required this.situacao,
    this.data,
  });

  final String titulo;
  final String? subtitulo;
  final SituacaoEtapa situacao;
  final String? data;
}

/// Etapas em trilha no topo de processos longos (matrícula, atribuição, certames, pedidos).
class TrilhaEtapas extends StatelessWidget {
  const TrilhaEtapas({
    super.key,
    required this.etapas,
    this.aoTocar,
  });

  final List<EtapaTrilha> etapas;
  final ValueChanged<int>? aoTocar;

  @override
  Widget build(BuildContext context) {
    if (etapas.isEmpty) return const SizedBox.shrink();
    return Superficie(
      padding: const EdgeInsets.symmetric(horizontal: Espaco.g, vertical: Espaco.m),
      child: LayoutBuilder(
        builder: (context, c) {
          final conteudo = Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (var i = 0; i < etapas.length; i++) ...[
                SizedBox(
                  width: c.maxWidth >= 720 ? (c.maxWidth - (etapas.length - 1) * 28) / etapas.length : 156,
                  child: _ItemEtapa(
                    indice: i,
                    etapa: etapas[i],
                    onTap: aoTocar == null ? null : () => aoTocar!(i),
                  ),
                ),
                if (i < etapas.length - 1)
                  Container(
                    width: 28,
                    height: 3,
                    margin: const EdgeInsets.only(top: 16),
                    decoration: BoxDecoration(
                      color: etapas[i].situacao == SituacaoEtapa.concluida ? Cores.sucesso : Cores.borda,
                      borderRadius: BorderRadius.circular(Raio.total),
                    ),
                  ),
              ],
            ],
          );
          if (c.maxWidth >= 720) return conteudo;
          return SingleChildScrollView(scrollDirection: Axis.horizontal, child: conteudo);
        },
      ),
    );
  }
}

class _ItemEtapa extends StatelessWidget {
  const _ItemEtapa({required this.indice, required this.etapa, this.onTap});
  final int indice;
  final EtapaTrilha etapa;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final (cor, icone) = switch (etapa.situacao) {
      SituacaoEtapa.concluida => (Cores.sucesso, Icons.check_rounded),
      SituacaoEtapa.atual => (Theme.of(context).colorScheme.primary, Icons.radio_button_checked_rounded),
      SituacaoEtapa.devolvida => (Cores.perigo, Icons.reply_rounded),
      SituacaoEtapa.pendente => (Cores.textoFraco, null),
    };

    return Toque(
      onTap: onTap,
      child: Column(
        children: [
          Stack(
            alignment: Alignment.center,
            clipBehavior: Clip.none,
            children: [
              if (etapa.situacao == SituacaoEtapa.atual) Positioned(child: Pulso(cor: cor, tamanho: 22)),
              AnimatedContainer(
                duration: const Duration(milliseconds: 240),
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: etapa.situacao == SituacaoEtapa.pendente ? Cores.fundo : cor,
                  shape: BoxShape.circle,
                  boxShadow: etapa.situacao == SituacaoEtapa.pendente ? null : Sombras.leve,
                ),
                child: Center(
                  child: icone != null
                      ? Icon(icone, size: 17, color: Colors.white)
                      : Text('${indice + 1}', style: t.bodySmall?.copyWith(fontWeight: FontWeight.w700, color: Cores.textoSuave)),
                ),
              ),
            ],
          ),
          const SizedBox(height: Espaco.p),
          Text(
            etapa.titulo,
            textAlign: TextAlign.center,
            style: t.bodyMedium?.copyWith(
              fontWeight: etapa.situacao == SituacaoEtapa.atual ? FontWeight.w700 : FontWeight.w600,
              color: etapa.situacao == SituacaoEtapa.pendente ? Cores.textoSuave : Cores.texto,
            ),
          ),
          if (etapa.subtitulo != null)
            Text(etapa.subtitulo!, textAlign: TextAlign.center, style: t.bodySmall),
          if (etapa.data != null)
            Text(etapa.data!, textAlign: TextAlign.center, style: t.bodySmall?.copyWith(color: cor, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}

/// Layout responsivo "lista à esquerda + detalhe ao lado" (referência Delivery CRM / Fleet).
class SplitDetalhe extends StatelessWidget {
  const SplitDetalhe({
    super.key,
    required this.lista,
    required this.detalhe,
    this.quebra = 920,
    this.flexLista = 4,
    this.flexDetalhe = 6,
  });

  final Widget lista;
  final Widget detalhe;
  final double quebra;
  final int flexLista;
  final int flexDetalhe;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth >= quebra) {
          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(flex: flexLista, child: lista),
              const SizedBox(width: Espaco.g),
              Expanded(flex: flexDetalhe, child: detalhe),
            ],
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            lista,
            const SizedBox(height: Espaco.g),
            detalhe,
          ],
        );
      },
    );
  }
}

/// Abre o comprovante oficial estilo ticket com QR Code usando [mostrarModal].
Future<void> mostrarComprovanteOficialModal(
  BuildContext context, {
  required String titulo,
  required String subtitulo,
  required String codigoValidacao,
  required List<({String rotulo, String valor})> campos,
  String selo = 'Documento autenticado digitalmente',
  String? resumoIA,
}) {
  return mostrarModal<void>(
    context,
    titulo: titulo,
    subtitulo: subtitulo,
    conteudo: (ctx) => _ConteudoComprovanteOficial(
      titulo: titulo,
      codigoValidacao: codigoValidacao,
      campos: campos,
      selo: selo,
      resumoIA: resumoIA,
    ),
    acoes: (ctx) => [
      TextButton(onPressed: () => Navigator.of(ctx).pop(), child: const Text('Fechar')),
      OutlinedButton.icon(
        onPressed: () {
          Navigator.of(ctx).pop();
          ScaffoldMessenger.of(ctx).showSnackBar(
            SnackBar(content: Text('PDF oficial gerado ($codigoValidacao).')),
          );
        },
        icon: const Icon(Icons.picture_as_pdf_outlined, size: 18),
        label: const Text('Baixar PDF'),
      ),
      FilledButton.icon(
        onPressed: () {
          Navigator.of(ctx).pop();
          ScaffoldMessenger.of(ctx).showSnackBar(
            SnackBar(content: Text('Documento enviado para impressão ($codigoValidacao).')),
          );
        },
        icon: const Icon(Icons.print_outlined, size: 18),
        label: const Text('Imprimir'),
      ),
    ],
  );
}

class _ConteudoComprovanteOficial extends StatelessWidget {
  const _ConteudoComprovanteOficial({
    required this.titulo,
    required this.codigoValidacao,
    required this.campos,
    required this.selo,
    this.resumoIA,
  });

  final String titulo;
  final String codigoValidacao;
  final List<({String rotulo, String valor})> campos;
  final String selo;
  final String? resumoIA;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (resumoIA != null) ...[
          BlocoLeituraIA(titulo: 'Conferência automática', resumo: resumoIA!, nivel: NivelLeituraIA.baixo),
          const SizedBox(height: Espaco.g),
        ],
        Container(
          padding: const EdgeInsets.all(Espaco.gg),
          decoration: BoxDecoration(color: Cores.fundo, borderRadius: BorderRadius.circular(Raio.g), border: Border.all(color: Cores.borda)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(color: Theme.of(context).colorScheme.primary, borderRadius: BorderRadius.circular(Raio.m)),
                    child: const Icon(Icons.account_balance_rounded, color: Colors.white, size: 24),
                  ),
                  const SizedBox(width: Espaco.m),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('PREFEITURA MUNICIPAL · SECRETARIA DE EDUCAÇÃO', style: t.bodySmall?.copyWith(fontWeight: FontWeight.w700)),
                        Text(titulo, style: t.titleMedium),
                      ],
                    ),
                  ),
                  Etiqueta(selo, cor: Cores.sucesso, icone: Icons.verified_outlined),
                ],
              ),
              const Padding(padding: EdgeInsets.symmetric(vertical: Espaco.m), child: Divider()),
              Wrap(
                spacing: Espaco.gg,
                runSpacing: Espaco.m,
                children: [
                  for (final c in campos)
                    ConstrainedBox(
                      constraints: const BoxConstraints(minWidth: 180, maxWidth: 260),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(c.rotulo, style: t.bodySmall),
                          Text(c.valor, style: t.bodyMedium?.copyWith(fontWeight: FontWeight.w600)),
                        ],
                      ),
                    ),
                ],
              ),
              const SizedBox(height: Espaco.g),
              Container(
                padding: const EdgeInsets.all(Espaco.m),
                decoration: BoxDecoration(color: Cores.superficie, borderRadius: BorderRadius.circular(Raio.m), border: Border.all(color: Cores.borda)),
                child: Row(
                  children: [
                    Container(
                      width: 64,
                      height: 64,
                      decoration: BoxDecoration(color: Color.lerp(Cores.superficie, Theme.of(context).colorScheme.primary, 0.09), borderRadius: BorderRadius.circular(Raio.p)),
                      child: const Icon(Icons.qr_code_2_rounded, size: 50, color: Cores.texto),
                    ),
                    const SizedBox(width: Espaco.m),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Validação pública via QR Code', style: t.titleMedium?.copyWith(fontSize: 14)),
                          Text('Chave: $codigoValidacao', style: t.bodySmall?.copyWith(fontWeight: FontWeight.w700, color: Theme.of(context).colorScheme.primary)),
                          Text('Conferência aberta no portal oficial sem necessidade de login.', style: t.bodySmall),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
