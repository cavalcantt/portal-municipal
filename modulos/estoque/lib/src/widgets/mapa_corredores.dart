import 'package:cadastros/cadastros.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nucleo_ui/nucleo_ui.dart';

import '../dados/providers.dart';
import '../dominio/enderecos.dart';
import 'mapa_galpao.dart';

/// Os corredores do local em folha: cada um com quantas posições estão
/// ocupadas. Tocar num corredor abre as posições dele, e tocar numa posição
/// leva direto para a operação — tudo sem sair do mapa.
Future<void> abrirCorredores(BuildContext context, WidgetRef ref, LocalEstoque local, CelulaMapa Function(int, int) celula) async {
  const formas = [FormaCaixa3D.esteira, FormaCaixa3D.pilha, FormaCaixa3D.palete, FormaCaixa3D.caixa];
  final cad = ref.read(cadastrosProvider);
  final porEndereco = ref.read(enderecosProvider).porEndereco(local.codigo);
  int ocupadasNo(int c) => [
    for (var n = 0; n < local.niveis; n++)
      if (!celula(n, c).vazia) n,
  ].length;

  final corredor = await mostrarCartaoAcao<int>(
    context,
    construir: (ctx) => ConteudoCartaoAcao(
      ilustracao: const Caixa3D(forma: FormaCaixa3D.palete, tamanho: 72),
      titulo: local.nome,
      texto: 'Escolha o corredor para ver as posições.',
      miolo: Grade(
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
              aoTocar: () => Navigator.pop(ctx, c),
            ),
        ],
      ),
      principal: 'Fechar',
      aoPrincipal: () => Navigator.pop(ctx),
    ),
  );
  if (corredor == null || !context.mounted) return;
  await abrirPosicoesDoCorredor(context, local, corredor, celula);
}

/// As posições de um corredor, de cima para baixo. Tocar numa abre a operação.
Future<void> abrirPosicoesDoCorredor(BuildContext context, LocalEstoque local, int corredor, CelulaMapa Function(int, int) celula) {
  final sigla = local.corredores[corredor];
  return mostrarCartaoAcao<void>(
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
                    final cel = celula(n, corredor);
                    return ListTile(
                      contentPadding: const EdgeInsets.symmetric(horizontal: Espaco.m),
                      leading: Container(
                        width: 44,
                        height: 32,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(color: Cores.superficie, borderRadius: BorderRadius.circular(Raio.p)),
                        child: Text(
                          '$sigla-${n + 1}',
                          style: t.bodySmall?.copyWith(fontWeight: FontWeight.w800, color: Cores.texto),
                        ),
                      ),
                      title: Text(
                        cel.vazia ? 'Livre' : cel.titulo ?? cel.sigla ?? '',
                        style: t.bodyMedium?.copyWith(fontWeight: FontWeight.w600, color: cel.vazia ? Cores.textoSuave : Cores.texto),
                      ),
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

class _CartaoCorredor extends StatelessWidget {
  const _CartaoCorredor({required this.sigla, required this.nome, required this.forma, required this.ocupadas, required this.total, required this.aoTocar});
  final String sigla;
  final String nome;
  final FormaCaixa3D forma;
  final int ocupadas;
  final int total;
  final VoidCallback aoTocar;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final cor = Theme.of(context).colorScheme.primary;
    return Semantics(
      button: true,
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
                  Container(
                    width: 30,
                    height: 30,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(color: cor.withValues(alpha: .10), shape: BoxShape.circle),
                    child: Text(
                      sigla,
                      style: TextStyle(fontWeight: FontWeight.w800, color: cor),
                    ),
                  ),
                  const Spacer(),
                  Caixa3D(forma: forma, tamanho: 56, cor: cor, sombra: false),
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
