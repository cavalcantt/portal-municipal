import 'package:flutter/material.dart';

import '../tema/tokens.dart';
import 'grade_funcional_modelos.dart';
import 'grade_funcional_motor.dart';
import 'modal.dart';

/// Modal de criação e gestão de colunas calculadas básicas em tempo real.
void mostrarCalculadoraGradeModal<T>(
  BuildContext context, {
  required List<ColunaGrade<T>> colunasNumericas,
  required List<ColunaCalculada<T>> calculadasAtuais,
  required T? exemploItem,
  required Map<String, ColunaGrade<T>> mapaColunas,
  required void Function(ColunaCalculada<T> nova) aoAdicionar,
  required void Function(String chave) aoRemover,
}) {
  if (colunasNumericas.isEmpty) return;

  final nomeCtrl = TextEditingController();
  final constanteCtrl = TextEditingController(text: '100');
  var chaveA = colunasNumericas.first.chave;
  var chaveB = colunasNumericas.length > 1 ? colunasNumericas[1].chave : colunasNumericas.first.chave;
  var operacao = OperacaoCalculo.adicao;
  var usarConstante = colunasNumericas.length == 1;

  String tituloSugerido() {
    final a = mapaColunas[chaveA]?.titulo ?? chaveA;
    final b = usarConstante ? constanteCtrl.text.trim() : (mapaColunas[chaveB]?.titulo ?? chaveB);
    return '$a ${operacao.simbolo} $b';
  }

  mostrarModal<void>(
    context,
    titulo: 'Calculadora de Colunas (fx)',
    subtitulo: 'Combine colunas numéricas ou constantes com soma, subtração, multiplicação, divisão e %',
    conteudo: (ctx) => StatefulBuilder(
      builder: (ctx, setM) {
        final t = Theme.of(ctx).textTheme;
        final cor = Theme.of(ctx).colorScheme.primary;
        final valConst = MotorGradeFuncional.parseNumero(constanteCtrl.text) ?? 0;

        final rascunho = ColunaCalculada<T>(
          chave: 'calc_prev',
          titulo: nomeCtrl.text.trim().isEmpty ? tituloSugerido() : nomeCtrl.text.trim(),
          chaveA: chaveA,
          chaveB: usarConstante ? null : chaveB,
          constanteB: usarConstante ? valConst : null,
          operacao: operacao,
        );
        final previa = exemploItem != null
            ? rascunho.formatar(rascunho.calcular(exemploItem, mapaColunas))
            : '—';

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              controller: nomeCtrl,
              onChanged: (_) => setM(() {}),
              decoration: InputDecoration(
                labelText: 'Nome da nova coluna',
                hintText: 'Sugestão: ${tituloSugerido()}',
              ),
            ),
            const SizedBox(height: Espaco.m),
            DropdownButtonFormField<String>(
              initialValue: chaveA,
              decoration: const InputDecoration(labelText: 'Coluna A (Operando 1)'),
              items: [
                for (final c in colunasNumericas)
                  DropdownMenuItem(value: c.chave, child: Text(c.titulo)),
              ],
              onChanged: (v) => setM(() => chaveA = v ?? chaveA),
            ),
            const SizedBox(height: Espaco.m),
            Text('Operação matemática', style: t.bodySmall?.copyWith(fontWeight: FontWeight.w700)),
            const SizedBox(height: Espaco.p),
            Wrap(
              spacing: Espaco.p,
              runSpacing: Espaco.p,
              children: [
                for (final op in OperacaoCalculo.values)
                  ChoiceChip(
                    selected: operacao == op,
                    label: Text(op.descricao),
                    onSelected: (_) => setM(() => operacao = op),
                  ),
              ],
            ),
            const SizedBox(height: Espaco.m),
            Wrap(
              spacing: Espaco.p,
              runSpacing: Espaco.p,
              children: [
                ChoiceChip(
                  selected: !usarConstante,
                  label: const Text('Usar outra coluna (B)'),
                  onSelected: colunasNumericas.length < 2 ? null : (_) => setM(() => usarConstante = false),
                ),
                ChoiceChip(
                  selected: usarConstante,
                  label: const Text('Usar número fixo'),
                  onSelected: (_) => setM(() => usarConstante = true),
                ),
              ],
            ),
            const SizedBox(height: Espaco.m),
            if (!usarConstante)
              DropdownButtonFormField<String>(
                initialValue: chaveB,
                decoration: const InputDecoration(labelText: 'Coluna B (Operando 2)'),
                items: [
                  for (final c in colunasNumericas)
                    DropdownMenuItem(value: c.chave, child: Text(c.titulo)),
                ],
                onChanged: (v) => setM(() => chaveB = v ?? chaveB),
              )
            else
              TextField(
                controller: constanteCtrl,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                onChanged: (_) => setM(() {}),
                decoration: const InputDecoration(labelText: 'Valor numérico fixo (B)', hintText: 'Ex.: 100 ou 1,15'),
              ),
            const SizedBox(height: Espaco.m),
            Container(
              padding: const EdgeInsets.all(Espaco.m),
              decoration: BoxDecoration(
                color: Color.lerp(Cores.superficie, cor, 0.08),
                borderRadius: BorderRadius.circular(Raio.m),
                border: Border.all(color: cor.withValues(alpha: 0.2)),
              ),
              child: Row(
                children: [
                  Icon(Icons.functions_rounded, color: cor),
                  const SizedBox(width: Espaco.p),
                  Expanded(
                    child: Text(
                      'Fórmula: ${rascunho.resumoFormula(mapaColunas)} · 1º reg. = $previa',
                      style: t.bodyMedium?.copyWith(fontWeight: FontWeight.w700, color: cor),
                    ),
                  ),
                ],
              ),
            ),
            if (calculadasAtuais.isNotEmpty) ...[
              const SizedBox(height: Espaco.g),
              Text('Colunas calculadas ativas (${calculadasAtuais.length})', style: t.titleSmall),
              const SizedBox(height: Espaco.p),
              for (final calc in calculadasAtuais)
                Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: Cores.fundo,
                      borderRadius: BorderRadius.circular(Raio.m),
                      border: Border.all(color: Cores.borda),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            '${calc.titulo} (${calc.resumoFormula(mapaColunas)})',
                            style: t.bodySmall?.copyWith(fontWeight: FontWeight.w600),
                          ),
                        ),
                        IconButton(
                          tooltip: 'Remover cálculo',
                          onPressed: () {
                            aoRemover(calc.chave);
                            Navigator.of(ctx).pop();
                          },
                          icon: const Icon(Icons.delete_outline_rounded, size: 18, color: Cores.perigo),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ],
        );
      },
    ),
    acoes: (ctx) => [
      TextButton(onPressed: () => Navigator.of(ctx).pop(), child: const Text('Fechar')),
      FilledButton.icon(
        onPressed: () {
          final valConst = MotorGradeFuncional.parseNumero(constanteCtrl.text) ?? 0;
          aoAdicionar(
            ColunaCalculada<T>(
              chave: 'calc_${DateTime.now().microsecondsSinceEpoch}',
              titulo: nomeCtrl.text.trim().isEmpty ? tituloSugerido() : nomeCtrl.text.trim(),
              chaveA: chaveA,
              chaveB: usarConstante ? null : chaveB,
              constanteB: usarConstante ? valConst : null,
              operacao: operacao,
            ),
          );
          Navigator.of(ctx).pop();
        },
        icon: const Icon(Icons.add_rounded, size: 18),
        label: const Text('Adicionar coluna'),
      ),
    ],
  );
}

/// Modal para personalizar visibilidade, ordem, agrupamento e densidade da grade.
void mostrarColunasGradeModal<T>(
  BuildContext context, {
  required List<ColunaGrade<T>> colunasOrdenadas,
  required Set<String> chavesVisiveis,
  required DensidadeGrade densidade,
  required String? colunaAgrupamento,
  required void Function(
    List<ColunaGrade<T>> ordem,
    Set<String> visiveis,
    DensidadeGrade novaDensidade,
    String? novoAgrupamento,
  ) aoAplicar,
}) {
  final ordem = [...colunasOrdenadas];
  final visiveis = {...chavesVisiveis};
  var dens = densidade;
  var agrupamento = colunaAgrupamento;
  final agrupaveis = [for (final c in colunasOrdenadas) if (c.agrupavel) c];

  mostrarModal<void>(
    context,
    titulo: 'Colunas, Agrupamento e Densidade',
    subtitulo: 'Personalize a exibição da grade funcional',
    conteudo: (ctx) => StatefulBuilder(
      builder: (ctx, setM) {
        final t = Theme.of(ctx).textTheme;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Densidade das linhas', style: t.titleSmall),
            const SizedBox(height: Espaco.p),
            Wrap(
              spacing: Espaco.p,
              children: [
                for (final d in DensidadeGrade.values)
                  ChoiceChip(
                    selected: dens == d,
                    label: Text(d.rotulo),
                    onSelected: (_) => setM(() => dens = d),
                  ),
              ],
            ),
            if (agrupaveis.isNotEmpty) ...[
              const SizedBox(height: Espaco.g),
              DropdownButtonFormField<String?>(
                initialValue: agrupamento,
                decoration: const InputDecoration(labelText: 'Agrupar registros por'),
                items: [
                  const DropdownMenuItem<String?>(value: null, child: Text('Sem agrupamento')),
                  for (final c in agrupaveis)
                    DropdownMenuItem<String?>(value: c.chave, child: Text(c.titulo)),
                ],
                onChanged: (v) => setM(() => agrupamento = v),
              ),
            ],
            const SizedBox(height: Espaco.g),
            Text('Colunas visíveis (${visiveis.length}/${ordem.length})', style: t.titleSmall),
            const SizedBox(height: Espaco.p),
            for (var i = 0; i < ordem.length; i++)
              Container(
                margin: const EdgeInsets.only(bottom: 6),
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
                decoration: BoxDecoration(
                  color: Cores.fundo,
                  borderRadius: BorderRadius.circular(Raio.m),
                  border: Border.all(color: Cores.borda),
                ),
                child: Row(
                  children: [
                    Checkbox(
                      value: visiveis.contains(ordem[i].chave),
                      onChanged: (v) => setM(() {
                        if (v == true) {
                          visiveis.add(ordem[i].chave);
                        } else if (visiveis.length > 1) {
                          visiveis.remove(ordem[i].chave);
                        }
                      }),
                    ),
                    Expanded(child: Text(ordem[i].titulo, style: t.bodyMedium)),
                    IconButton(
                      tooltip: 'Mover acima',
                      onPressed: i == 0
                          ? null
                          : () => setM(() {
                                final item = ordem.removeAt(i);
                                ordem.insert(i - 1, item);
                              }),
                      icon: const Icon(Icons.arrow_upward_rounded, size: 18),
                    ),
                    IconButton(
                      tooltip: 'Mover abaixo',
                      onPressed: i == ordem.length - 1
                          ? null
                          : () => setM(() {
                                final item = ordem.removeAt(i);
                                ordem.insert(i + 1, item);
                              }),
                      icon: const Icon(Icons.arrow_downward_rounded, size: 18),
                    ),
                  ],
                ),
              ),
          ],
        );
      },
    ),
    acoes: (ctx) => [
      TextButton(onPressed: () => Navigator.of(ctx).pop(), child: const Text('Cancelar')),
      FilledButton(
        onPressed: () {
          aoAplicar(ordem, visiveis, dens, agrupamento);
          Navigator.of(ctx).pop();
        },
        child: const Text('Aplicar à grade'),
      ),
    ],
  );
}
