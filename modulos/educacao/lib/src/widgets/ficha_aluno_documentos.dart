import 'package:flutter/material.dart';
import 'package:nucleo_ui/nucleo_ui.dart';

import '../dominio/modelos.dart';
import '../dominio/rede.dart';
import 'visualizador_documento_modal.dart';

/// Aba de Documentações do aluno com abas de fichário trapezoidais arredondadas e visualizador oficial.
class AbaDocumentacoesAluno extends StatefulWidget {
  const AbaDocumentacoesAluno({
    super.key,
    required this.aluno,
    required this.rede,
  });

  final Aluno aluno;
  final RedeEducacao rede;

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
        rotuloAba: 'Escolares',
        descricao: 'Histórico escolar, matrícula, boletins bimestrais e fichas',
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
        rotuloAba: 'Pessoais',
        descricao: 'Certidão de nascimento, RG, CPF e comprovante de endereço',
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
          rotuloAba: 'Laudos & PEI',
          descricao: 'Laudo médico pericial, PEI individualizado e PTI da saúde',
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
        rotuloAba: 'Saúde & Termos',
        descricao: 'Declaração de vacinas, autorizações e termo de imagem',
        qtd: 2,
        cor: CorPasta3D.verde,
        etiqueta: 'Saúde',
        docs: [
          (nome: 'Declaração de Vacinação Atualizada.pdf', data: '15/01/2026', tipo: 'PDF', status: 'Em dia'),
          (nome: 'Termo de Autorização de Imagem e Transporte.pdf', data: '02/02/2026', tipo: 'PDF', status: 'Assinado'),
        ],
      ),
    ];

    if (_pastaSelecionada >= pastas.length) {
      _pastaSelecionada = 0;
    }
    final pastaAtual = pastas[_pastaSelecionada];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Abas estilo Fichário com cantos arredondados ("WITH ROUND CORNERS")
        AbasPastaFichario(
          alturaAba: 42,
          corFundoAtivo: Cores.superficie,
          corLinhaBase: const Color(0xFFCBD5E1),
          indiceSelecionado: _pastaSelecionada,
          aoSelecionar: (idx) => setState(() => _pastaSelecionada = idx),
          itens: pastas.map((p) {
            return ItemAbaPasta(
              titulo: p.rotuloAba,
              quantidade: p.qtd,
              cor: p.cor.principal,
              icone: IconePasta3D(tamanho: 22, cor: p.cor),
            );
          }).toList(),
        ),

        // Corpo da Pasta Aberta (conecta com a aba ativa superior)
        Expanded(
          child: Container(
            padding: const EdgeInsets.all(Espaco.m),
            decoration: const BoxDecoration(
              color: Cores.superficie,
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(Raio.m),
                bottomRight: Radius.circular(Raio.m),
              ),
              border: Border(
                left: BorderSide(color: Color(0xFFCBD5E1)),
                right: BorderSide(color: Color(0xFFCBD5E1)),
                bottom: BorderSide(color: Color(0xFFCBD5E1)),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Banner informativo da pasta selecionada
                Container(
                  padding: const EdgeInsets.all(Espaco.m),
                  decoration: BoxDecoration(
                    color: pastaAtual.cor.principal.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(Raio.p),
                    border: Border.all(color: pastaAtual.cor.principal.withValues(alpha: 0.25)),
                  ),
                  child: Row(
                    children: [
                      IconePasta3D(tamanho: 44, cor: pastaAtual.cor),
                      const SizedBox(width: Espaco.m),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Text(
                                  pastaAtual.titulo,
                                  style: t.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                                ),
                                const SizedBox(width: Espaco.p),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: pastaAtual.cor.principal.withValues(alpha: 0.2),
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Text(
                                    pastaAtual.etiqueta,
                                    style: TextStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.w700,
                                      color: pastaAtual.cor.escura,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 2),
                            Text(
                              pastaAtual.descricao,
                              style: t.bodySmall?.copyWith(color: Cores.textoSuave),
                            ),
                          ],
                        ),
                      ),
                      FilledButton.tonalIcon(
                        onPressed: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Documento pronto para digitalização/anexo.')),
                          );
                        },
                        icon: const Icon(Icons.cloud_upload_outlined, size: 16),
                        label: const Text('Anexar'),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: Espaco.m),

                // Lista de Documentos
                Expanded(
                  child: ListView.separated(
                    itemCount: pastaAtual.docs.length,
                    separatorBuilder: (_, _) => const Divider(height: 1),
                    itemBuilder: (context, index) {
                      final doc = pastaAtual.docs[index];
                      return ListTile(
                        dense: true,
                        leading: CircleAvatar(
                          radius: 17,
                          backgroundColor: pastaAtual.cor.principal.withValues(alpha: 0.15),
                          child: Icon(Icons.picture_as_pdf_rounded, size: 18, color: pastaAtual.cor.escura),
                        ),
                        title: Text(
                          doc.nome,
                          style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                        ),
                        subtitle: Text(
                          'Data de envio: ${doc.data} · ${doc.status}',
                          style: const TextStyle(fontSize: 11),
                        ),
                        trailing: Wrap(
                          spacing: Espaco.xs,
                          children: [
                            // Botão Visualizar Documento (abre o visualizador in-app)
                            FilledButton.tonalIcon(
                              style: FilledButton.styleFrom(
                                visualDensity: VisualDensity.compact,
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                              ),
                              onPressed: () {
                                mostrarVisualizadorDocumentoModal(
                                  context,
                                  nomeArquivo: doc.nome,
                                  pastaNome: pastaAtual.titulo,
                                  aluno: a,
                                  rede: widget.rede,
                                  dataEnvio: doc.data,
                                  status: doc.status,
                                );
                              },
                              icon: const Icon(Icons.visibility_outlined, size: 15),
                              label: const Text('Visualizar', style: TextStyle(fontSize: 12)),
                            ),
                            IconButton(
                              tooltip: 'Baixar arquivo',
                              icon: const Icon(Icons.download_rounded, size: 18),
                              onPressed: () {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(content: Text('Download do arquivo ${doc.nome} iniciado.')),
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
