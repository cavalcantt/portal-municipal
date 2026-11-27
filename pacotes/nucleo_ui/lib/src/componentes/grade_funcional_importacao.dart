import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../tema/tokens.dart';
import 'cartoes.dart';
import 'grade_funcional_modelos.dart';
import 'grade_funcional_motor.dart';
import 'modal.dart';
import 'textos.dart';

/// Modal de importação em lote via CSV, TSV ou colagem direta do Excel/Planilhas.
void mostrarImportacaoGradeModal(
  BuildContext context, {
  required String titulo,
  required List<String> colunasEsperadas,
  required String exemploCsv,
  required int Function(List<List<String>> linhas, List<String> cabecalhos) aoConfirmarImportacao,
}) {
  final controlador = TextEditingController();
  var erro = '';

  mostrarModal<void>(
    context,
    titulo: 'Importar para $titulo',
    subtitulo: 'Cole dados do Excel/Planilhas (Ctrl+V) ou CSV separado por ; ou ,',
    conteudo: (ctx) => StatefulBuilder(
      builder: (ctx, setM) {
        final t = Theme.of(ctx).textTheme;
        final cor = Theme.of(ctx).colorScheme.primary;
        final res = MotorGradeFuncional.analisarCsvOuTexto(controlador.text);
        final sepNome = switch (res.separador) {
          '\t' => 'Tabulação (Excel / Planilhas)',
          ',' => 'Vírgula (,)',
          _ => 'Ponto e vírgula (;)',
        };

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Aviso(
              titulo: 'Colunas esperadas',
              texto: '${colunasEsperadas.join(' · ')}. A primeira linha deve conter os cabeçalhos.',
              cor: Cores.info,
              icone: Icons.table_view_rounded,
            ),
            const SizedBox(height: Espaco.m),
            Wrap(
              spacing: Espaco.p,
              runSpacing: Espaco.p,
              children: [
                OutlinedButton.icon(
                  onPressed: () => setM(() {
                    controlador.text = exemploCsv;
                    erro = '';
                  }),
                  icon: const Icon(Icons.auto_fix_high_rounded, size: 17),
                  label: const Text('Carregar modelo CSV'),
                ),
                OutlinedButton.icon(
                  onPressed: () async {
                    final dados = await Clipboard.getData(Clipboard.kTextPlain);
                    final texto = dados?.text?.trim() ?? '';
                    if (!ctx.mounted) return;
                    setM(() {
                      if (texto.isEmpty) {
                        erro = 'Área de transferência vazia. Copie uma tabela primeiro.';
                      } else {
                        controlador.text = texto;
                        erro = '';
                      }
                    });
                  },
                  icon: const Icon(Icons.content_paste_rounded, size: 17),
                  label: const Text('Colar da área de transferência'),
                ),
                if (controlador.text.isNotEmpty)
                  TextButton.icon(
                    onPressed: () => setM(() {
                      controlador.clear();
                      erro = '';
                    }),
                    icon: const Icon(Icons.clear_rounded, size: 17),
                    label: const Text('Limpar'),
                  ),
              ],
            ),
            const SizedBox(height: Espaco.m),
            TextField(
              controller: controlador,
              maxLines: 6,
              minLines: 4,
              onChanged: (_) => setM(() => erro = ''),
              decoration: const InputDecoration(
                labelText: 'Conteúdo CSV / TSV',
                hintText: 'Cole aqui linhas do Excel, LibreOffice Calc ou arquivo .csv...',
                alignLabelWithHint: true,
              ),
              style: t.bodyMedium?.copyWith(fontFamily: 'monospace'),
            ),
            if (erro.isNotEmpty) ...[
              const SizedBox(height: Espaco.p),
              Etiqueta(erro, cor: Cores.perigo, icone: Icons.error_outline_rounded),
            ],
            if (res.colunas.isNotEmpty) ...[
              const SizedBox(height: Espaco.m),
              Wrap(
                spacing: Espaco.p,
                runSpacing: Espaco.p,
                children: [
                  Etiqueta(
                    '${Formato.plural(res.linhas.length, 'linha')} ${res.linhas.length == 1 ? 'pronta' : 'prontas'}',
                    cor: cor,
                    icone: Icons.table_rows_rounded,
                  ),
                  Etiqueta('${res.colunas.length} colunas · $sepNome', cor: Cores.info),
                ],
              ),
              const SizedBox(height: Espaco.p),
              _PreviaTabelaImportacao(resultado: res),
            ],
          ],
        );
      },
    ),
    acoes: (ctx) => [
      TextButton(onPressed: () => Navigator.of(ctx).pop(), child: const Text('Cancelar')),
      ListenableBuilder(
        listenable: controlador,
        builder: (_, _) {
          final res = MotorGradeFuncional.analisarCsvOuTexto(controlador.text);
          return FilledButton.icon(
            onPressed: res.linhas.isEmpty
                ? null
                : () {
                    final importados = aoConfirmarImportacao(res.linhas, res.colunas);
                    Navigator.of(ctx).pop();
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          '${Formato.plural(importados, 'registro')} ${importados == 1 ? 'importado' : 'importados'} para a grade.',
                        ),
                      ),
                    );
                  },
            icon: const Icon(Icons.file_download_done_rounded, size: 18),
            label: Text('Importar ${Formato.plural(res.linhas.length, 'registro')}'),
          );
        },
      ),
    ],
  );
}

class _PreviaTabelaImportacao extends StatelessWidget {
  const _PreviaTabelaImportacao({required this.resultado});
  final ResultadoImportacaoGrade resultado;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final cor = Theme.of(context).colorScheme.primary;
    final amostra = resultado.linhas.take(4).toList();

    return Container(
      decoration: BoxDecoration(
        color: Cores.fundo,
        borderRadius: BorderRadius.circular(Raio.m),
        border: Border.all(color: Cores.borda),
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.all(Espaco.p),
        child: DataTable(
          headingRowHeight: 34,
          dataRowMinHeight: 32,
          dataRowMaxHeight: 40,
          horizontalMargin: 10,
          columnSpacing: 16,
          headingTextStyle: t.labelSmall?.copyWith(color: cor, fontWeight: FontWeight.w700),
          columns: [for (final c in resultado.colunas) DataColumn(label: Text(c))],
          rows: [
            for (final linha in amostra)
              DataRow(cells: [for (final v in linha) DataCell(Text(v, style: t.bodySmall))]),
          ],
        ),
      ),
    );
  }
}
