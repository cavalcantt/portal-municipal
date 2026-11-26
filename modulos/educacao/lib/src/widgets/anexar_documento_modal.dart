import 'package:flutter/material.dart';
import 'package:nucleo_ui/nucleo_ui.dart';

import '../dominio/modelos.dart';

/// Modal para envio, digitalização e leitura OCR de documentos do aluno.
Future<void> mostrarAnexarDocumentoModal(
  BuildContext context, {
  required Aluno aluno,
  required String pastaPadrao,
  required void Function(String pasta, String nomeArquivo) aoSalvar,
}) {
  return mostrarModal(
    context,
    titulo: 'Anexar Documento',
    subtitulo: '${aluno.nome} · Pasta: $pastaPadrao',
    conteudo: (ctx) => _ConteudoAnexarDocumento(
      aluno: aluno,
      pastaPadrao: pastaPadrao,
      aoSalvar: (pasta, nome) {
        aoSalvar(pasta, nome);
        Navigator.pop(ctx);
      },
    ),
  );
}

class _ConteudoAnexarDocumento extends StatefulWidget {
  const _ConteudoAnexarDocumento({
    required this.aluno,
    required this.pastaPadrao,
    required this.aoSalvar,
  });

  final Aluno aluno;
  final String pastaPadrao;
  final void Function(String pasta, String nome) aoSalvar;

  @override
  State<_ConteudoAnexarDocumento> createState() => _ConteudoAnexarDocumentoState();
}

class _ConteudoAnexarDocumentoState extends State<_ConteudoAnexarDocumento> {
  late String _pastaSelecionada;
  late final TextEditingController _nomeController;
  bool _processandoOcr = false;
  bool _arquivoCarregado = false;
  String? _resumoOcr;

  final _opcoesPastas = const [
    'Documentos Escolares',
    'Documentos Pessoais',
    'Laudos e Inclusão',
    'Termos e Saúde',
  ];

  @override
  void initState() {
    super.initState();
    _pastaSelecionada = _opcoesPastas.contains(widget.pastaPadrao) ? widget.pastaPadrao : _opcoesPastas.first;
    _nomeController = TextEditingController(text: 'Novo Documento Digitalizado.pdf');
  }

  @override
  void dispose() {
    _nomeController.dispose();
    super.dispose();
  }

  void _simularOcr() async {
    setState(() {
      _processandoOcr = true;
      _arquivoCarregado = false;
      _resumoOcr = null;
    });

    await Future<void>.delayed(const Duration(milliseconds: 650));
    if (!mounted) return;

    setState(() {
      _processandoOcr = false;
      _arquivoCarregado = true;
      _nomeController.text = 'Documento Convalidação 2026.pdf';
      _resumoOcr = 'Leitura OCR concluída: Reconhecido carimbo oficial, CPF do responsável e conformidade da assinatura.';
    });
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Seleção da Pasta de destino
          Text('Pasta de Destino', style: t.labelMedium?.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: Espaco.xs),
          DropdownButtonFormField<String>(
            initialValue: _pastaSelecionada,
            decoration: const InputDecoration(
              isDense: true,
              border: OutlineInputBorder(),
              prefixIcon: Icon(Icons.folder_outlined, size: 20),
            ),
            items: _opcoesPastas.map((p) => DropdownMenuItem(value: p, child: Text(p, style: const TextStyle(fontSize: 13)))).toList(),
            onChanged: (v) {
              if (v != null) setState(() => _pastaSelecionada = v);
            },
          ),
          const SizedBox(height: Espaco.m),

          // Nome do arquivo
          Text('Nome do Documento / Arquivo', style: t.labelMedium?.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: Espaco.xs),
          TextFormField(
            controller: _nomeController,
            decoration: const InputDecoration(
              isDense: true,
              border: OutlineInputBorder(),
              prefixIcon: Icon(Icons.description_outlined, size: 20),
            ),
          ),
          const SizedBox(height: Espaco.m),

          // Área de Arrastar / Upload / Scanner
          Container(
            padding: const EdgeInsets.all(Espaco.g),
            decoration: BoxDecoration(
              color: Cores.fundo,
              borderRadius: BorderRadius.circular(Raio.m),
              border: Border.all(
                color: _arquivoCarregado ? Cores.sucesso : const Color(0xFFCBD5E1),
                width: _arquivoCarregado ? 1.5 : 1,
              ),
            ),
            child: Column(
              children: [
                if (_processandoOcr) ...[
                  const CircularProgressIndicator(strokeWidth: 3),
                  const SizedBox(height: Espaco.m),
                  Text('Processando OCR e validação digital...', style: t.bodySmall?.copyWith(fontWeight: FontWeight.w600)),
                ] else if (_arquivoCarregado) ...[
                  const Icon(Icons.check_circle_rounded, color: Cores.sucesso, size: 40),
                  const SizedBox(height: Espaco.p),
                  Text('Arquivo Carregado e Validado', style: t.titleSmall?.copyWith(fontWeight: FontWeight.w700, color: Cores.sucesso)),
                  const SizedBox(height: Espaco.xs),
                  Text(_resumoOcr ?? '', style: t.bodySmall?.copyWith(fontSize: 11, color: Cores.textoSuave), textAlign: TextAlign.center),
                ] else ...[
                  const Icon(Icons.cloud_upload_outlined, color: Cores.primaria, size: 40),
                  const SizedBox(height: Espaco.p),
                  Text('Arraste o arquivo ou use a câmera/scanner', style: t.titleSmall?.copyWith(fontWeight: FontWeight.w600)),
                  const SizedBox(height: Espaco.xs),
                  Text('Formatos aceitos: PDF, JPG, PNG (máx. 15 MB)', style: t.bodySmall?.copyWith(fontSize: 11, color: Cores.textoFraco)),
                  const SizedBox(height: Espaco.m),
                  FilledButton.tonalIcon(
                    onPressed: _simularOcr,
                    icon: const Icon(Icons.document_scanner_rounded, size: 18),
                    label: const Text('Carregar com Leitura OCR'),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: Espaco.g),

          // Botões de confirmação
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              OutlinedButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Cancelar'),
              ),
              const SizedBox(width: Espaco.p),
              FilledButton.icon(
                onPressed: () {
                  final nome = _nomeController.text.trim();
                  if (nome.isEmpty) return;
                  widget.aoSalvar(_pastaSelecionada, nome);
                },
                icon: const Icon(Icons.save_outlined, size: 18),
                label: const Text('Salvar na Pasta'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
