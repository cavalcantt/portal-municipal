import 'package:cadastros/cadastros.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:nucleo_ui/nucleo_ui.dart';

import '../dados/providers.dart';
import '../dominio/motor.dart';
import '../widgets/ficha_item.dart';

/// Estrutura do estoque em níveis: estoque (nível 1) → categorias que ele
/// guarda (nível 2) → itens com saldo (nível 3). É igual para qualquer
/// organização: só muda o que está cadastrado.
class EstruturaTela extends ConsumerStatefulWidget {
  const EstruturaTela({super.key});

  static const passos = [
    PassoAjuda(
      titulo: 'Estrutura do estoque',
      texto: 'Nível 1 é o estoque (o local). Nível 2 são as categorias que ele guarda (Alimentícia, Pneus, Plantas). Nível 3 são os itens, com o saldo daquele estoque.',
    ),
    PassoAjuda(alvo: 'estoques', titulo: 'Escolha o estoque', texto: 'Cada cartão é um estoque com o valor guardado nele. As categorias de cada um vêm do cadastro de locais.'),
    PassoAjuda(alvo: 'arvore', titulo: 'Abrir e fechar', texto: 'Toque na categoria para ver os itens. Toque no item para abrir a ficha.'),
  ];

  @override
  ConsumerState<EstruturaTela> createState() => _EstruturaTelaState();
}

class _EstruturaTelaState extends ConsumerState<EstruturaTela> {
  String? _estoque;
  final _abertas = <String>{};

  @override
  Widget build(BuildContext context) {
    final cad = ref.watch(cadastrosProvider);
    final motor = ref.watch(motorProvider);
    final t = Theme.of(context).textTheme;
    final cor = Theme.of(context).colorScheme.primary;
    final estoques = cad.locaisAtivos;
    final atual = estoques.firstWhere((l) => l.codigo == _estoque, orElse: () => estoques.first);
    double valorLocal(LocalEstoque l) => motor.saldos.where((s) => s.local == l.codigo).fold(0.0, (v, s) => v + s.quantidade * motor.custoMedio(s.item));
    final categorias = [
      for (final c in cad.categoriasAtivas)
        if (atual.guarda(c)) c,
    ];
    List<ItemCadastro> itensDe(CategoriaItem c) => [
      for (final i in cad.itens)
        if (i.ativo && i.categoria == c && motor.saldoItem(i.codigo, local: atual.codigo) > 0) i,
    ];

    return TelaPadrao(
      titulo: 'Estrutura do estoque',
      subtitulo: 'Estoque → categorias → itens',
      passos: EstruturaTela.passos,
      filhos: [
        AlvoAjuda(
          id: 'estoques',
          child: Grade(
            maxColunas: 4,
            larguraMinima: 220,
            filhos: [
              for (final (n, l) in estoques.indexed)
                Superficie(
                  onTap: () => setState(() => _estoque = l.codigo),
                  padding: const EdgeInsets.all(Espaco.g),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 36,
                            height: 36,
                            decoration: BoxDecoration(color: l.codigo == atual.codigo ? cor : cor.withValues(alpha: .1), borderRadius: BorderRadius.circular(Raio.m)),
                            child: Icon(l.tipo.icone, size: 18, color: l.codigo == atual.codigo ? Colors.white : cor),
                          ),
                          const SizedBox(width: Espaco.p),
                          Expanded(child: Text('Estoque ${n + 1}', style: t.bodySmall)),
                        ],
                      ),
                      const SizedBox(height: Espaco.p),
                      Text(l.nome, style: t.titleMedium),
                      Text(l.categorias.isEmpty ? 'Todas as categorias' : [for (final p in l.categorias) cad.categoria(p)?.nome ?? p].join(', '), style: t.bodySmall),
                      const SizedBox(height: Espaco.p),
                      Text(Formato.moeda(valorLocal(l), casas: 0), style: t.titleMedium?.copyWith(color: cor)),
                    ],
                  ),
                ),
            ],
          ),
        ),
        AlvoAjuda(
          id: 'arvore',
          child: Secao(
            titulo: atual.nome,
            subtitulo: '${Formato.plural(categorias.length, 'categoria')} · ${atual.tipo.rotulo}',
            acao: OutlinedButton.icon(onPressed: () => context.go('/estoque/locais'), icon: const Icon(Icons.edit_outlined, size: 18), label: const Text('Editar estoques')),
            child: categorias.isEmpty
                ? const EstadoVazio(titulo: 'Nenhuma categoria', texto: 'Diga em Locais e prateleiras o que este estoque guarda.')
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (final c in categorias) ...[
                        _Categoria(
                          categoria: c,
                          itens: itensDe(c),
                          aberta: _abertas.contains('${atual.codigo}|${c.prefixo}'),
                          aoTocar: () => setState(() {
                            final k = '${atual.codigo}|${c.prefixo}';
                            _abertas.contains(k) ? _abertas.remove(k) : _abertas.add(k);
                          }),
                          motor: motor,
                          local: atual.codigo,
                        ),
                        const SizedBox(height: Espaco.p),
                      ],
                    ],
                  ),
          ),
        ),
      ],
    );
  }
}

class _Categoria extends ConsumerWidget {
  const _Categoria({required this.categoria, required this.itens, required this.aberta, required this.aoTocar, required this.motor, required this.local});
  final CategoriaItem categoria;
  final List<ItemCadastro> itens;
  final bool aberta;
  final VoidCallback aoTocar;
  final MotorEstoque motor;
  final String local;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = Theme.of(context).textTheme;
    final cor = Theme.of(context).colorScheme.primary;
    final valor = itens.fold(0.0, (s, i) => s + motor.saldoItem(i.codigo, local: local) * motor.custoMedio(i.codigo));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Toque(
          onTap: aoTocar,
          child: Container(
            padding: const EdgeInsets.all(Espaco.m),
            decoration: BoxDecoration(color: Cores.fundo, borderRadius: BorderRadius.circular(Raio.m)),
            child: Row(
              children: [
                AnimatedRotation(turns: aberta ? .25 : 0, duration: const Duration(milliseconds: 180), child: const Icon(Icons.chevron_right_rounded)),
                const SizedBox(width: Espaco.p),
                Icon(categoria.icone, color: cor, size: 20),
                const SizedBox(width: Espaco.p),
                Expanded(
                  child: Text('${categoria.nome} · ${Formato.plural(itens.length, 'item', 'itens')}', style: t.bodyMedium?.copyWith(fontWeight: FontWeight.w600)),
                ),
                Text(Formato.moeda(valor, casas: 0), style: t.bodyMedium),
              ],
            ),
          ),
        ),
        AnimatedSize(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOutCubic,
          child: !aberta
              ? const SizedBox(width: double.infinity)
              : Padding(
                  padding: const EdgeInsets.only(left: Espaco.xg, top: Espaco.p),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (itens.isEmpty) Text('Nenhum item com saldo aqui.', style: t.bodySmall),
                      for (final i in itens)
                        Toque(
                          onTap: () => abrirFichaItem(context, ref, i.codigo),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 6, horizontal: Espaco.p),
                            child: Row(
                              children: [
                                SizedBox(
                                  width: 44,
                                  child: Text(i.codigo, style: t.bodySmall?.copyWith(fontWeight: FontWeight.w700)),
                                ),
                                Expanded(child: Text(i.descricao, style: t.bodyMedium)),
                                Text(
                                  '${Formato.quantidade(motor.saldoItem(i.codigo, local: local))} ${i.unidade}',
                                  style: t.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
                                ),
                              ],
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
        ),
      ],
    );
  }
}
