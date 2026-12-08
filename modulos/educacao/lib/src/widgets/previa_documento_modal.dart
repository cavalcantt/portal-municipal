import 'package:flutter/material.dart';
import 'package:nucleo_ui/nucleo_ui.dart';

import '../dominio/documento.dart';

/// Modal para prévia de documento escolar oficial com QR Code de validação.
Future<void> mostrarPreviaDocumentoModal(
  BuildContext context, {
  required DocumentoEscolar documento,
}) {
  return mostrarModal(
    context,
    titulo: documento.tipo.titulo,
    subtitulo: '${documento.aluno.nome} · Código: ${documento.codigoAutenticidade}',
    conteudo: (ctx) => _ConteudoPreviaDocumento(documento: documento),
  );
}

class _ConteudoPreviaDocumento extends StatelessWidget {
  const _ConteudoPreviaDocumento({required this.documento});
  final DocumentoEscolar documento;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final d = documento;

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Leitura do Relatório (avaliação prévia antes de imprimir)
          Container(
            padding: const EdgeInsets.all(Espaco.m),
            decoration: BoxDecoration(
              color: Cores.infoSuave,
              borderRadius: BorderRadius.circular(Raio.m),
              border: Border.all(color: Cores.info.withValues(alpha: .3)),
            ),
            child: Row(
              children: [
                const Icon(Icons.verified_outlined, color: Cores.info, size: 24),
                const SizedBox(width: Espaco.m),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Leitura do Documento pelo Sistema', style: t.titleMedium?.copyWith(fontSize: 14)),
                      const SizedBox(height: 2),
                      Text(
                        'Matrícula ativa, dados validados e frequência registrada em ${Formato.porcento(d.aluno.frequencia)}. '
                        'Autenticação criptográfica pronta para validação pública via QR Code.',
                        style: t.bodySmall,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: Espaco.g),

          // Folha de Declaração Oficial
          Container(
            padding: const EdgeInsets.all(Espaco.gg),
            decoration: BoxDecoration(
              color: Cores.superficie,
              borderRadius: BorderRadius.circular(Raio.m),
              border: Border.all(color: Cores.borda),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const Icon(Icons.account_balance_rounded, size: 44, color: Cores.primaria),
                const SizedBox(height: Espaco.p),
                Text('ESTADO DE SÃO PAULO · PREFEITURA MUNICIPAL', style: t.bodySmall?.copyWith(fontWeight: FontWeight.w700, letterSpacing: .5)),
                Text('SECRETARIA MUNICIPAL DE EDUCAÇÃO', style: t.bodySmall),
                Text(d.escola.nome.toUpperCase(), style: t.titleMedium),
                const SizedBox(height: Espaco.p),
                const Divider(),
                const SizedBox(height: Espaco.g),

                Text(d.tipo.titulo.toUpperCase(), style: t.titleLarge?.copyWith(fontWeight: FontWeight.w700)),
                const SizedBox(height: Espaco.gg),

                Text(
                  'Declaramos para os devidos fins de direito que o(a) aluno(a) ${d.aluno.nome}, '
                  'nascido(a) em ${Formato.data(d.aluno.nascimento)}, filho(a) de ${d.aluno.responsavel}, '
                  'encontra-se regularmente matriculado(a) nesta unidade escolar no presente ano letivo, '
                  'apresentando frequência de ${Formato.porcento(d.aluno.frequencia)}.\n\n'
                  'Finalidade declarada: ${d.finalidade}.\n\n'
                  'Por ser a expressão da verdade, firmamos o presente documento com assinatura digital.',
                  style: t.bodyMedium?.copyWith(height: 1.6),
                  textAlign: TextAlign.justify,
                ),
                const SizedBox(height: Espaco.xg),

                // Bloco de Validação por QR Code
                Container(
                  padding: const EdgeInsets.all(Espaco.m),
                  decoration: BoxDecoration(
                    color: Cores.fundo,
                    borderRadius: BorderRadius.circular(Raio.m),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 72,
                        height: 72,
                        decoration: BoxDecoration(
                          color: Cores.superficie,
                          borderRadius: BorderRadius.circular(Raio.p),
                          border: Border.all(color: Cores.borda),
                        ),
                        child: const Icon(Icons.qr_code_2_rounded, size: 60, color: Cores.texto),
                      ),
                      const SizedBox(width: Espaco.m),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Chave de autenticidade digital:', style: t.bodySmall?.copyWith(fontWeight: FontWeight.w700)),
                            SelectableText(d.codigoAutenticidade, style: t.bodySmall?.copyWith(fontFamily: 'monospace')),
                            const SizedBox(height: 2),
                            Text(
                              'Aponte a câmera para conferir a autenticidade no portal da prefeitura.',
                              style: t.bodySmall?.copyWith(color: Cores.textoFraco, fontSize: 11),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: Espaco.g),

          // Botões de Ação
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
                    const SnackBar(content: Text('Documento com QR Code baixado em PDF.')),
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
                    const SnackBar(content: Text('Enviando documento oficial para impressão...')),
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
