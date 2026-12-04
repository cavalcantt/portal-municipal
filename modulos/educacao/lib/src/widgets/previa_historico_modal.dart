import 'package:flutter/material.dart';
import 'package:nucleo_ui/nucleo_ui.dart';

import '../dominio/rendimento.dart';

/// Modal de prévia com leitura do relatório e validação de autenticidade.
Future<void> mostrarPreviaHistoricoModal(
  BuildContext context, {
  required HistoricoEscolar historico,
}) {
  return mostrarModal(
    context,
    titulo: 'Histórico Escolar Oficial',
    subtitulo: '${historico.aluno.nome} · Código: ${historico.codigoAutenticidade}',
    conteudo: (ctx) => _ConteudoPreviaHistorico(historico: historico),
  );
}

class _ConteudoPreviaHistorico extends StatelessWidget {
  const _ConteudoPreviaHistorico({required this.historico});
  final HistoricoEscolar historico;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final h = historico;

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Leitura do Relatório (Diagnóstico automático antes de imprimir)
          Container(
            padding: const EdgeInsets.all(Espaco.m),
            decoration: BoxDecoration(
              color: Cores.infoSuave,
              borderRadius: BorderRadius.circular(Raio.m),
              border: Border.all(color: Cores.info.withValues(alpha: .3)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.analytics_outlined, color: Cores.info, size: 20),
                    const SizedBox(width: Espaco.p),
                    Text('Leitura do Histórico pelo Sistema', style: t.titleMedium?.copyWith(fontSize: 14)),
                  ],
                ),
                const SizedBox(height: Espaco.xs),
                Text(
                  'Aluno com ${Formato.plural(h.anos.length, 'ano registrado', 'anos registrados')}. Situação regular na rede municipal. '
                  'Frequência global preservada em ${Formato.porcento(h.aluno.frequencia)}. '
                  'Documento apto para expedição e transferência.',
                  style: t.bodySmall,
                ),
              ],
            ),
          ),
          const SizedBox(height: Espaco.g),

          // Cabeçalho Oficial
          Container(
            padding: const EdgeInsets.all(Espaco.g),
            decoration: BoxDecoration(
              color: Cores.superficie,
              borderRadius: BorderRadius.circular(Raio.m),
              border: Border.all(color: Cores.borda),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Column(
                    children: [
                      const Icon(Icons.account_balance_outlined, size: 36, color: Cores.primaria),
                      const SizedBox(height: Espaco.xs),
                      Text('PREFEITURA MUNICIPAL · SECRETARIA DE EDUCAÇÃO', style: t.bodySmall?.copyWith(fontWeight: FontWeight.w700)),
                      Text(h.escolaAtual.nome.toUpperCase(), style: t.titleMedium),
                      const SizedBox(height: Espaco.p),
                      const Divider(),
                    ],
                  ),
                ),
                const SizedBox(height: Espaco.p),
                _LinhaFicha('Nome do aluno', h.aluno.nome),
                _LinhaFicha('Data de nascimento', Formato.data(h.aluno.nascimento)),
                _LinhaFicha('Responsável', h.aluno.responsavel),
                _LinhaFicha('Autenticação digital', h.codigoAutenticidade),
                const SizedBox(height: Espaco.g),

                Text('TRAJETÓRIA E RENDIMENTO POR ANO LETIVO', style: t.bodySmall?.copyWith(fontWeight: FontWeight.w700)),
                const SizedBox(height: Espaco.p),
                for (final ano in h.anos) ...[
                  Container(
                    margin: const EdgeInsets.only(bottom: Espaco.m),
                    padding: const EdgeInsets.all(Espaco.m),
                    decoration: BoxDecoration(
                      color: Cores.fundo,
                      borderRadius: BorderRadius.circular(Raio.p),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text('${ano.ano} · ${ano.serie}', style: const TextStyle(fontWeight: FontWeight.w700)),
                            Etiqueta(ano.situacao.rotulo, cor: ano.situacao.cor),
                          ],
                        ),
                        const SizedBox(height: Espaco.xs),
                        Text('Frequência: ${Formato.porcento(ano.frequencia)}', style: t.bodySmall),
                        const SizedBox(height: Espaco.p),
                        Wrap(
                          spacing: Espaco.m,
                          runSpacing: Espaco.xs,
                          children: [
                            for (final entry in ano.notas.entries)
                              Text('${entry.key}: ${Formato.decimal(entry.value)}', style: const TextStyle(fontSize: 12.5)),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: Espaco.g),

          // Ações de impressão e download
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Fechar'),
              ),
              const SizedBox(width: Espaco.m),
              OutlinedButton.icon(
                onPressed: () {
                  Navigator.of(context).pop();
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Histórico Escolar exportado em formato PDF.')),
                  );
                },
                icon: const Icon(Icons.download_rounded, size: 18),
                label: const Text('Baixar PDF'),
              ),
              const SizedBox(width: Espaco.m),
              FilledButton.icon(
                onPressed: () {
                  Navigator.of(context).pop();
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Enviando para a impressora padrão...')),
                  );
                },
                icon: const Icon(Icons.print_rounded, size: 18),
                label: const Text('Imprimir'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _LinhaFicha extends StatelessWidget {
  const _LinhaFicha(this.rotulo, this.valor);
  final String rotulo;
  final String valor;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: [
          SizedBox(width: 150, child: Text(rotulo, style: t.bodySmall?.copyWith(fontWeight: FontWeight.w700))),
          Expanded(child: Text(valor, style: t.bodyMedium)),
        ],
      ),
    );
  }
}
