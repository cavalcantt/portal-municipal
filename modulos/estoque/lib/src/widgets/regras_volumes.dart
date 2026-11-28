import 'package:cadastros/cadastros.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nucleo_ui/nucleo_ui.dart';

import '../dados/providers.dart';
import 'dica_posicao.dart';

/// Regras da prateleira: a partir de quanto o mapa mostra 5, 3, 2 e 1
/// volumes. Dois ajustes valem para todos os itens; o exemplo mostra na hora
/// como fica um item com o mínimo e o máximo que a pessoa digitar.
Future<void> abrirRegrasPrateleira(BuildContext context, WidgetRef ref) {
  var regra = ref.read(configuracaoProvider).regraVolumes;
  final minimo = TextEditingController(text: '200');
  final maximo = TextEditingController(text: '1000');
  return abrirFormularioSimples(
    context,
    titulo: 'Regras da prateleira',
    subtitulo: 'Quantos volumes o mapa mostra em cada faixa de saldo. Vale para todos os itens, pelo mínimo e o máximo de cada um.',
    textoSalvar: 'Salvar regras',
    sucesso: 'Regras salvas. O mapa já usa as novas faixas.',
    campos: (ctx, set) {
      final t = Theme.of(ctx).textTheme;
      final mi = numero(minimo.text) ?? 0;
      final ma = numero(maximo.text) ?? 0;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Tudo certo (5 volumes)', style: t.titleSmall),
          Text('A partir de ${regra.cheioPctMaximo}% do máximo. Entre o mínimo e esse ponto, mostra 3 (diminuindo).', style: t.bodySmall),
          Slider(
            value: regra.cheioPctMaximo.toDouble(),
            min: 30,
            max: 100,
            divisions: 14,
            label: '${regra.cheioPctMaximo}% do máximo',
            onChanged: (v) => set(() => regra = regra.copyWith(cheioPctMaximo: v.round())),
          ),
          const SizedBox(height: Espaco.m),
          Text('Atenção (2) ou acabando (1)', style: t.titleSmall),
          Text('Abaixo do mínimo é atenção. Abaixo de ${regra.atencaoPctMinimo}% do mínimo vira acabando.', style: t.bodySmall),
          Slider(
            value: regra.atencaoPctMinimo.toDouble(),
            min: 10,
            max: 90,
            divisions: 16,
            label: '${regra.atencaoPctMinimo}% do mínimo',
            onChanged: (v) => set(() => regra = regra.copyWith(atencaoPctMinimo: v.round())),
          ),
          const SizedBox(height: Espaco.g),
          Text('Exemplo', style: t.titleSmall),
          const SizedBox(height: Espaco.p),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: minimo,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Mínimo do item'),
                  onChanged: (_) => set(() {}),
                ),
              ),
              const SizedBox(width: Espaco.m),
              Expanded(
                child: TextField(
                  controller: maximo,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Máximo do item'),
                  onChanged: (_) => set(() {}),
                ),
              ),
            ],
          ),
          const SizedBox(height: Espaco.m),
          Container(
            padding: const EdgeInsets.all(Espaco.m),
            decoration: BoxDecoration(color: Cores.fundo, borderRadius: BorderRadius.circular(Raio.m)),
            child: FaixasDoItem(minimo: mi, maximo: ma, unidade: 'un', regra: regra),
          ),
          const SizedBox(height: Espaco.m),
          const DicaSistema(texto: 'O número de volumes é um padrão para ler de longe, não a quantidade real. Quem abaixa do mínimo também gera aviso para compras.'),
        ],
      );
    },
    salvar: () {
      if (regra.cheioPctMaximo < 30) return 'Tudo certo precisa começar em pelo menos 30% do máximo.';
      ref.read(configuracaoProvider.notifier).salvar(ref.read(configuracaoProvider).copyWith(regraVolumes: regra));
      return null;
    },
  );
}
