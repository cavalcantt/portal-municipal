import 'package:flutter/material.dart';
import 'package:nucleo_ui/nucleo_ui.dart';

import '../dominio/modelos.dart';

/// Aba de Documentações do aluno com pastinhas 3D e gerenciamento de arquivos.
class AbaDocumentacoesAluno extends StatefulWidget {
  const AbaDocumentacoesAluno({super.key, required this.aluno});

  final Aluno aluno;

  @override
  State<AbaDocumentacoesAluno> createState() => _AbaDocumentacoesAlunoState();
}

class _AbaDocumentacoesAlunoState extends State<AbaDocumentacoesAluno> {
  int _pastaSelecionada = 0;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final a = widget.aluno;
    final i = a.inclusao;
    final temInclusao = i != null;

    final pastas = [
      (
        titulo: 'Documentos Escolares',
        descricao: 'Histórico, matrícula, boletins e declarações',
        qtd: 4,
        cor: CorPasta3D.amarela,
        etiqueta: 'Oficiais',
        docs: [
          (nome: 'Declaração de Matrícula 2026.pdf', data: '15/01/2026', tipo: 'PDF', status: 'Autenticado com QR Code'),
          (nome: 'Histórico Escolar Oficial.pdf', data: '20/12/2025', tipo: 'PDF', status: 'Válido'),
          (nome: 'Boletim Bimestral 1º Bimestre.pdf', data: '28/04/2026', tipo: 'PDF', status: 'Homologado'),
          (nome: 'Ficha de Frequência Escolar.pdf', data: '10/05/2026', tipo: 'PDF', status: 'Emitido'),
        ],
      ),
      (
        titulo: 'Documentos Pessoais',
        descricao: 'Certidão, RG, CPF e comprovante de endereço',
        qtd: 3,
        cor: CorPasta3D.azul,
        etiqueta: 'Identificação',
        docs: [
          (nome: 'Certidão de Nascimento Digitalizada.pdf', data: '05/02/2024', tipo: 'PDF', status: 'Validado por OCR'),
          (nome: 'Comprovante de Residência Atualizado.pdf', data: '10/01/2026', tipo: 'PDF', status: 'Conferido'),
          (nome: 'Documento do Responsável (RG/CPF).pdf', data: '05/02/2024', tipo: 'PDF', status: 'Conferido'),
        ],
      ),
      if (temInclusao)
        (
          titulo: 'Laudos e Inclusão',
          descricao: 'Laudo médico, PEI individualizado e PTI da saúde',
          qtd: 3,
          cor: CorPasta3D.roxa,
          etiqueta: 'Especial',
          docs: [
            (nome: 'Laudo Médico Especializado (${i.condicao.rotulo}).pdf', data: '12/03/2025', tipo: 'PDF', status: 'Homologado'),
            (nome: 'Plano Educacional Individualizado (PEI).pdf', data: '10/02/2026', tipo: 'PDF', status: 'Em andamento'),
            (nome: 'Encaminhamento Multidisciplinar (PTI).pdf', data: '20/02/2026', tipo: 'PDF', status: 'Ativo'),
          ],
        ),
      (
        titulo: 'Termos e Saúde',
        descricao: 'Carteira de vacinação, termo de imagem e autorizações',
        qtd: 2,
        cor: CorPasta3D.verde,
        etiqueta: 'Saúde',
        docs: [
          (nome: 'Declaração de Vacinação Atualizada.pdf', data: '15/01/2026', tipo: 'PDF', status: 'Em dia'),
          (nome: 'Termo de Autorização de Imagem e Transporte.pdf', data: '02/02/2026', tipo: 'PDF', status: 'Assinado'),
        ],
      ),
    ];

    final pastaAtual = _pastaSelecionada < pastas.length ? pastas[_pastaSelecionada] : pastas.first;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Pastas 3D com rolagem horizontal fluida e respiro para elevação
        SizedBox(
          height: 108,
          child: ListView.separated(
            padding: const EdgeInsets.only(top: 6, bottom: 6, left: 2, right: 2),
            clipBehavior: Clip.none,
            scrollDirection: Axis.horizontal,
            itemCount: pastas.length,
            separatorBuilder: (_, _) => const SizedBox(width: Espaco.p),
            itemBuilder: (_, idx) {
              final p = pastas[idx];
              return SizedBox(
                width: 180,
                child: CartaoPasta3D(
                  titulo: p.titulo,
                  quantidade: p.qtd,
                  descricao: p.descricao,
                  selecionada: _pastaSelecionada == idx,
                  cor: p.cor,
                  etiquetaDestaque: p.etiqueta,
                  aoTocar: () => setState(() => _pastaSelecionada = idx),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: Espaco.m),

        // Lista de Documentos
        Expanded(
          child: Container(
            padding: const EdgeInsets.all(Espaco.m),
            decoration: BoxDecoration(
              color: Cores.superficie,
              borderRadius: BorderRadius.circular(Raio.m),
              border: Border.all(color: Cores.borda),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: Espaco.p,
                  runSpacing: Espaco.xs,
                  children: [
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconePasta3D(tamanho: 24, cor: pastaAtual.cor),
                        const SizedBox(width: Espaco.p),
                        Text(
                          '${pastaAtual.titulo} (${pastaAtual.docs.length})',
                          style: t.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                        ),
                      ],
                    ),
                    FilledButton.tonalIcon(
                      onPressed: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Documento pronto para upload/digitalização.')),
                        );
                      },
                      icon: const Icon(Icons.cloud_upload_outlined, size: 16),
                      label: const Text('Anexar'),
                    ),
                  ],
                ),
                const Divider(height: Espaco.m),
                Expanded(
                  child: ListView.separated(
                    itemCount: pastaAtual.docs.length,
                    separatorBuilder: (_, _) => const Divider(height: 1),
                    itemBuilder: (_, index) {
                      final doc = pastaAtual.docs[index];
                      return ListTile(
                        dense: true,
                        leading: CircleAvatar(
                          radius: 16,
                          backgroundColor: pastaAtual.cor.principal.withValues(alpha: 0.15),
                          child: Icon(Icons.picture_as_pdf_rounded, size: 18, color: pastaAtual.cor.escura),
                        ),
                        title: Text(doc.nome, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                        subtitle: Text('Data de envio: ${doc.data} · ${doc.status}', style: const TextStyle(fontSize: 11)),
                        trailing: Wrap(
                          spacing: Espaco.xs,
                          children: [
                            IconButton(
                              tooltip: 'Visualizar',
                              icon: const Icon(Icons.visibility_outlined, size: 18),
                              onPressed: () {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(content: Text('Abrindo prévia de ${doc.nome}')),
                                );
                              },
                            ),
                            IconButton(
                              tooltip: 'Download',
                              icon: const Icon(Icons.download_rounded, size: 18),
                              onPressed: () {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(content: Text('Baixando ${doc.nome}...')),
                                );
                              },
                            ),
                          ],
                        ),
                      );
                    },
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
