import 'package:cadastros/cadastros.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nucleo/nucleo.dart';
import 'package:nucleo_ui/nucleo_ui.dart';

import '../dados/providers.dart';
import '../dominio/motor.dart';

/// Cores das fatias (status ficam de fora: estas são só para separar grupos).
const _paleta = [Color(0xFF2F4A7A), Color(0xFF3F8CFF), Color(0xFF1E9E6A), Color(0xFF8257E6), Color(0xFFD98A0F), Color(0xFF14B8A6), Color(0xFFE15A8A), Color(0xFF8B97AD)];

/// Os gráficos do estoque, abertos pelo botão "Ver gráficos" do painel.
class PainelGraficos extends ConsumerWidget {
  const PainelGraficos({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final motor = ref.watch(motorProvider);
    final cad = ref.watch(cadastrosProvider);
    final hoje = ref.watch(hojeProvider);
    final alertas = ref.watch(alertasProvider);
    final agora = DateTime.now();

    // 1. Entradas e saídas, 14 dias, com a linha do valor do estoque
    final dias = motor.movimentacaoDiaria(hoje: agora);
    final valores = List<double>.filled(dias.length, 0);
    var v = motor.valorTotal;
    for (var i = dias.length - 1; i >= 0; i--) {
      valores[i] = v;
      v = v - dias[i].entradas + dias[i].saidas;
    }

    // 2. Valor por categoria (pizza)
    final porCategoria = <CategoriaItem, double>{};
    for (final i in cad.itens) {
      final valor = motor.valorItem(i.codigo);
      if (valor > 0) porCategoria[i.categoria] = (porCategoria[i.categoria] ?? 0) + valor;
    }
    final cats = porCategoria.entries.toList()..sort((a, b) => b.value.compareTo(a.value));
    final fatiasCat = [
      for (final (k, e) in cats.take(7).indexed) Fatia(e.key.nome, e.value, _paleta[k]),
      if (cats.length > 7) Fatia('Outras', cats.skip(7).fold(0.0, (s, e) => s + e.value), _paleta.last),
    ];

    // 3. Saúde por categoria (radar): fração dos itens sem alerta de saldo nem validade
    final comAlerta = {
      for (final a in alertas)
        if (a.tipo != TipoAlerta.parado && a.tipo != TipoAlerta.acimaMaximo) a.item,
    };
    final radar = [
      for (final e in cats.take(7))
        () {
          final itens = cad.itens.where((i) => i.ativo && i.categoria == e.key).toList();
          final ok = itens.where((i) => !comAlerta.contains(i.codigo)).length;
          return ItemRadar(e.key.nome, itens.isEmpty ? 1 : ok / itens.length);
        }(),
    ];

    // 4. Saídas por setor em 30 dias (pizza)
    final desde = hoje.subtract(const Duration(days: 30));
    final porSetor = <String, double>{};
    for (final m in motor.movimentos) {
      if (!m.tipo.consome || m.quando.isBefore(desde)) continue;
      final s = m.setor ?? 'OPE';
      porSetor[s] = (porSetor[s] ?? 0) + m.quantidade * motor.custoMedio(m.item);
    }
    final setores = porSetor.entries.toList()..sort((a, b) => b.value.compareTo(a.value));

    // 5. O que mais sai (30 dias, em reais)
    final mais = motor.maisMovimentados(hoje: hoje, limite: 8);
    final maior = mais.isEmpty ? 1.0 : mais.first.quantidade * motor.custoMedio(mais.first.item);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Secao(
          titulo: 'Entradas e saídas',
          subtitulo: 'Últimos 14 dias, em reais, com o valor do estoque',
          child: GraficoColunasLinha(
            rotuloA: 'Entradas',
            rotuloB: 'Saídas',
            rotuloLinha: 'Valor do estoque',
            corA: Cores.sucesso,
            corB: Cores.inclusao,
            formatar: (x) => Formato.moeda(x, casas: 0),
            pontos: [for (final (i, d) in dias.indexed) PontoColunas(Formato.diaMes(d.dia), d.entradas, d.saidas, linha: valores[i])],
          ),
        ),
        const SizedBox(height: Espaco.m + 2),
        Grade(
          maxColunas: 3,
          larguraMinima: 320,
          filhos: [
            Secao(
              titulo: 'Onde está o dinheiro',
              subtitulo: 'Valor em estoque por categoria',
              child: Rosca(fatias: fatiasCat, centro: Formato.moedaCurta(motor.valorTotal), tamanho: 150),
            ),
            Secao(
              titulo: 'Saúde por categoria',
              subtitulo: 'Itens sem falta e sem vencer (100% = tudo em dia)',
              child: Center(child: radar.length < 3 ? const Text('Precisa de pelo menos 3 categorias com estoque.') : GraficoRadar(itens: radar, tamanho: 240)),
            ),
            Secao(
              titulo: 'Quem mais consome',
              subtitulo: 'Saídas por setor em 30 dias',
              child: Rosca(
                fatias: [for (final (k, e) in setores.take(8).indexed) Fatia(cad.setor(e.key)?.nome ?? e.key, e.value, _paleta[k])],
                centro: Formato.moedaCurta(setores.fold(0.0, (s, e) => s + e.value)),
                tamanho: 150,
              ),
            ),
          ],
        ),
        const SizedBox(height: Espaco.m + 2),
        Secao(
          titulo: 'O que mais sai',
          subtitulo: 'Últimos 30 dias, em reais',
          child: BarrasHorizontais(
            larguraRotulo: 300,
            itens: [
              for (final m in mais)
                ItemGrafico(cad.item(m.item)?.rotulo ?? m.item, m.quantidade * motor.custoMedio(m.item) / maior, texto: Formato.moeda(m.quantidade * motor.custoMedio(m.item), casas: 0)),
            ],
          ),
        ),
      ],
    );
  }
}
