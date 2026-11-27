import 'package:flutter/material.dart';

import '../tema/tokens.dart';
import 'modal.dart';
import 'tabela.dart';
import 'textos.dart';

/// Modal oficial de prévia antes da exportação de dados em Excel (CSV) ou PDF.
///
/// Segue a diretriz da plataforma: todo relatório/exportação conta com prévia em
/// tela e diagnóstico ("leitura do relatório") apontando o resumo antes de baixar.
Future<void> mostrarPreviaExportacaoModal(
  BuildContext context, {
  required String titulo,
  required String subtitulo,
  required List<String> colunas,
  required List<List<String>> linhas,
  String? leituraResumo,
  VoidCallback? aoBaixarExcel,
  VoidCallback? aoBaixarPdf,
}) {
  return mostrarModal(
    context,
    titulo: 'Prévia de exportação: $titulo',
    subtitulo: subtitulo,
    conteudo: (ctx) => _ConteudoPreviaExportacao(
      titulo: titulo,
      colunas: colunas,
      linhas: linhas,
      leituraResumo: leituraResumo,
      aoBaixarExcel: aoBaixarExcel,
      aoBaixarPdf: aoBaixarPdf,
    ),
  );
}

class _ConteudoPreviaExportacao extends StatelessWidget {
  const _ConteudoPreviaExportacao({
    required this.titulo,
    required this.colunas,
    required this.linhas,
    this.leituraResumo,
    this.aoBaixarExcel,
    this.aoBaixarPdf,
  });

  final String titulo;
  final List<String> colunas;
  final List<List<String>> linhas;
  final String? leituraResumo;
  final VoidCallback? aoBaixarExcel;
  final VoidCallback? aoBaixarPdf;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Diagnóstico / Leitura do relatório
          Container(
            padding: const EdgeInsets.all(Espaco.m),
            decoration: BoxDecoration(
              color: Cores.infoSuave,
              borderRadius: BorderRadius.circular(Raio.m),
              border: Border.all(color: Cores.info.withValues(alpha: .3)),
            ),
            child: Row(
              children: [
                const Icon(Icons.analytics_outlined, color: Cores.info, size: 24),
                const SizedBox(width: Espaco.m),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Leitura dos dados a exportar', style: t.titleMedium?.copyWith(fontSize: 14)),
                      const SizedBox(height: 2),
                      Text(
                        leituraResumo ??
                            'Total de ${Formato.plural(linhas.length, 'registro filtrado', 'registros filtrados')} e ${Formato.plural(linhas.length, 'pronto', 'prontos')} para exportação. '
                            'Selecione o formato desejado abaixo.',
                        style: t.bodySmall,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: Espaco.g),

          // Tabela de prévia (primeiros 15 registros para demonstração)
          Text('Amostra dos dados (${linhas.length} registros no total)', style: t.titleMedium),
          const SizedBox(height: Espaco.p),

          TabelaDados<List<String>>(
            colunas: [
              for (final (i, col) in colunas.indexed)
                ColunaTabela(
                  col,
                  (linha) => Text(
                    i < linha.length ? linha[i] : '—',
                    style: i == 0 ? const TextStyle(fontWeight: FontWeight.w600) : null,
                  ),
                  flex: i == 0 ? 2 : 1,
                ),
            ],
            linhas: linhas.take(15).toList(),
          ),
          const SizedBox(height: Espaco.g),

          // Botões de ação: Cancelar, Excel, PDF
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Fechar'),
              ),
              const SizedBox(width: Espaco.m),
              if (aoBaixarExcel != null)
                OutlinedButton.icon(
                  onPressed: () {
                    Navigator.of(context).pop();
                    aoBaixarExcel!();
                  },
                  icon: const Icon(Icons.table_view_outlined, size: 18, color: Cores.sucesso),
                  label: const Text('Baixar Excel (CSV)'),
                ),
              const SizedBox(width: Espaco.m),
              if (aoBaixarPdf != null)
                FilledButton.icon(
                  onPressed: () {
                    Navigator.of(context).pop();
                    aoBaixarPdf!();
                  },
                  icon: const Icon(Icons.picture_as_pdf_outlined, size: 18),
                  label: const Text('Exportar PDF'),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
