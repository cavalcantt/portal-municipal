import 'package:flutter/material.dart';
import 'package:nucleo_ui/nucleo_ui.dart';

import '../dominio/modelos.dart';
import '../dominio/rede.dart';

/// Abre o Visualizador de Documentos Oficial dentro do sistema.
Future<void> mostrarVisualizadorDocumentoModal(
  BuildContext context, {
  required String nomeArquivo,
  required String pastaNome,
  required Aluno aluno,
  required RedeEducacao rede,
  required String dataEnvio,
  required String status,
}) {
  return mostrarModal(
    context,
    titulo: 'Visualizador de Documentos',
    subtitulo: '$pastaNome · $nomeArquivo',
    acoes: (ctx) => [
      OutlinedButton.icon(
        onPressed: () {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Enviando $nomeArquivo para impressão oficial...')),
          );
        },
        icon: const Icon(Icons.print_outlined, size: 18),
        label: const Text('Imprimir'),
      ),
      FilledButton.icon(
        onPressed: () {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Download do arquivo $nomeArquivo iniciado.')),
          );
        },
        icon: const Icon(Icons.download_rounded, size: 18),
        label: const Text('Baixar PDF'),
      ),
    ],
    conteudo: (ctx) => _ConteudoVisualizador(
      nomeArquivo: nomeArquivo,
      pastaNome: pastaNome,
      aluno: aluno,
      rede: rede,
      dataEnvio: dataEnvio,
      status: status,
    ),
  );
}

class _ConteudoVisualizador extends StatelessWidget {
  const _ConteudoVisualizador({
    required this.nomeArquivo,
    required this.pastaNome,
    required this.aluno,
    required this.rede,
    required this.dataEnvio,
    required this.status,
  });

  final String nomeArquivo;
  final String pastaNome;
  final Aluno aluno;
  final RedeEducacao rede;
  final String dataEnvio;
  final String status;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final codigoAutenticidade = 'GUAR-2026-${aluno.id.padLeft(4, '0')}-V88';
    final escolaNome = rede.escola(aluno.escolaId).nome;
    final turmaNome = rede.turma(aluno.turmaId).nome;
    final idade = aluno.idadeEm(rede.hoje);

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Barra de status de conformidade
          Container(
            padding: const EdgeInsets.symmetric(horizontal: Espaco.m, vertical: Espaco.p),
            decoration: BoxDecoration(
              color: Cores.sucessoSuave,
              borderRadius: BorderRadius.circular(Raio.m),
              border: Border.all(color: Cores.sucesso.withValues(alpha: 0.3)),
            ),
            child: Row(
              children: [
                const Icon(Icons.verified_user_rounded, color: Cores.sucesso, size: 22),
                const SizedBox(width: Espaco.p),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Documento Oficial Autenticado · $status',
                          style: t.labelLarge?.copyWith(fontWeight: FontWeight.w700, color: const Color(0xFF14532D))),
                      Text('Arquivo emitido pelo Portal Municipal com carimbo de tempo ICP-Brasil e validade jurídica.',
                          style: t.bodySmall?.copyWith(color: const Color(0xFF166534))),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: Espaco.m),

          // Folha A4 simulada com brasão e tipografia oficial
          Container(
            padding: const EdgeInsets.all(Espaco.g),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(Raio.m),
              border: Border.all(color: const Color(0xFFCBD5E1)),
              boxShadow: const [BoxShadow(color: Color(0x120F172A), blurRadius: 16, offset: Offset(0, 4))],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: Cores.primaria.withValues(alpha: 0.1),
                        shape: BoxShape.circle,
                        border: Border.all(color: Cores.primaria.withValues(alpha: 0.3)),
                      ),
                      child: const Icon(Icons.account_balance_rounded, color: Cores.primaria, size: 26),
                    ),
                    const SizedBox(width: Espaco.m),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('ESTADO DE SÃO PAULO · PREFEITURA DE GUARARAPES',
                              style: t.labelSmall?.copyWith(fontWeight: FontWeight.w800, letterSpacing: 0.5)),
                          Text('SECRETARIA MUNICIPAL DE EDUCAÇÃO',
                              style: t.labelMedium?.copyWith(fontWeight: FontWeight.w700, color: Cores.primaria)),
                          Text(escolaNome.toUpperCase(), style: t.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: Espaco.p),
                const Divider(thickness: 1.5, color: Color(0xFF0F172A)),
                const SizedBox(height: Espaco.m),

                Center(
                  child: Text(
                    _obterTituloOficial(nomeArquivo),
                    style: t.titleMedium?.copyWith(fontWeight: FontWeight.w800, letterSpacing: 0.6),
                    textAlign: TextAlign.center,
                  ),
                ),
                const SizedBox(height: Espaco.m),

                // Ficha de identificação
                Container(
                  padding: const EdgeInsets.all(Espaco.m),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF8FAFC),
                    borderRadius: BorderRadius.circular(Raio.p),
                    border: Border.all(color: const Color(0xFFE2E8F0)),
                  ),
                  child: Column(
                    children: [
                      _LinhaCampo(rotulo: 'Nome do(a) Aluno(a)', valor: aluno.nome),
                      const SizedBox(height: 4),
                      _LinhaCampo(rotulo: 'Data de Nascimento', valor: '${Formato.data(aluno.nascimento)} ($idade anos)'),
                      const SizedBox(height: 4),
                      _LinhaCampo(rotulo: 'Filiação / Responsável', valor: aluno.responsavel),
                      const SizedBox(height: 4),
                      _LinhaCampo(rotulo: 'Turma / Ano Letivo', valor: '$turmaNome · Ano Letivo 2026'),
                      const SizedBox(height: 4),
                      _LinhaCampo(rotulo: 'Registro Geral (RGA)', valor: 'RGA-2026-${aluno.id.padLeft(5, '0')}'),
                    ],
                  ),
                ),
                const SizedBox(height: Espaco.m),

                _construirCorpoEspecifico(context),
                const SizedBox(height: Espaco.g),

                // Selo QR Code
                Container(
                  padding: const EdgeInsets.all(Espaco.m),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF1F5F9),
                    borderRadius: BorderRadius.circular(Raio.p),
                    border: Border.all(color: const Color(0xFFCBD5E1)),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 64,
                        height: 64,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(color: const Color(0xFF94A3B8)),
                        ),
                        child: const Icon(Icons.qr_code_2_rounded, size: 56, color: Color(0xFF0F172A)),
                      ),
                      const SizedBox(width: Espaco.m),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('CHAVE DE AUTENTICAÇÃO DIGITAL',
                                style: t.labelSmall?.copyWith(fontWeight: FontWeight.w800, color: const Color(0xFF475569))),
                            Text(codigoAutenticidade,
                                style: const TextStyle(fontFamily: 'monospace', fontWeight: FontWeight.w800, color: Cores.primaria)),
                            const SizedBox(height: 2),
                            Text('Verifique em: portal.guararapes.sp.gov.br/autenticidade',
                                style: t.bodySmall?.copyWith(fontSize: 10, color: const Color(0xFF64748B))),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: Espaco.g),

                // Assinaturas
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        children: [
                          Container(width: 130, height: 1, color: const Color(0xFF64748B)),
                          const SizedBox(height: 4),
                          Text('Profa. Dirce Helena Siqueira', style: t.labelSmall?.copyWith(fontWeight: FontWeight.w700), textAlign: TextAlign.center),
                          Text('Diretora Escolar', style: t.bodySmall?.copyWith(fontSize: 10, color: const Color(0xFF64748B)), textAlign: TextAlign.center),
                        ],
                      ),
                    ),
                    const SizedBox(width: Espaco.m),
                    Expanded(
                      child: Column(
                        children: [
                          Container(width: 130, height: 1, color: const Color(0xFF64748B)),
                          const SizedBox(height: 4),
                          Text('Ana Paula Ribeiro', style: t.labelSmall?.copyWith(fontWeight: FontWeight.w700), textAlign: TextAlign.center),
                          Text('Secretária de Educação', style: t.bodySmall?.copyWith(fontSize: 10, color: const Color(0xFF64748B)), textAlign: TextAlign.center),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _obterTituloOficial(String arquivo) {
    final lower = arquivo.toLowerCase();
    if (lower.contains('dossiê') || lower.contains('dossie')) return 'DOSSIÊ ESCOLAR CONSOLIDADO E PRONTUÁRIO DO ALUNO';
    if (lower.contains('matrícula') || lower.contains('matricula')) return 'DECLARAÇÃO OFICIAL DE MATRÍCULA E FREQUÊNCIA';
    if (lower.contains('histórico') || lower.contains('historico')) return 'HISTÓRICO ESCOLAR UNIFICADO DO ENSINO FUNDAMENTAL';
    if (lower.contains('boletim')) return 'BOLETIM DE RENDIMENTO E AVALIAÇÃO CONTÍNUA';
    if (lower.contains('frequência') || lower.contains('frequencia')) return 'RELATÓRIO MUNICIPAL DE FREQUÊNCIA E INFREQUÊNCIA';
    if (lower.contains('nascimento') || lower.contains('certidão')) return 'CERTIDÃO DE NASCIMENTO (REPRODUÇÃO OCR VALIDADA)';
    if (lower.contains('laudo') || lower.contains('inclusão') || lower.contains('pei')) return 'LAUDO MÉDICO MULTIDISCIPLINAR E DIRETRIZES DE INCLUSÃO';
    if (lower.contains('vacinação') || lower.contains('vacinacao')) return 'DECLARAÇÃO MUNICIPAL DE ATUALIZAÇÃO VACINAL';
    return 'DOCUMENTO OFICIAL ESCOLAR MUNICIPAL';
  }

  Widget _construirCorpoEspecifico(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final lower = nomeArquivo.toLowerCase();

    if (lower.contains('dossiê') || lower.contains('dossie')) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('PRONTUÁRIO CONSOLIDADO E DOCUMENTAÇÃO INTEGRADA', style: t.labelSmall?.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: Espaco.p),
          Container(
            padding: const EdgeInsets.all(Espaco.m),
            decoration: BoxDecoration(
              color: const Color(0xFFF8FAFC),
              borderRadius: BorderRadius.circular(Raio.p),
              border: Border.all(color: const Color(0xFFCBD5E1)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    Icon(Icons.folder_shared_outlined, size: 18, color: Cores.primaria),
                    SizedBox(width: 8),
                    Text('Composição do Prontuário Escolar Oficial (4 Pastas Integradas):',
                        style: TextStyle(fontWeight: FontWeight.w700, fontSize: 11.5)),
                  ],
                ),
                const SizedBox(height: 8),
                Text('• Pasta 1: Documentos Escolares (Matrícula, Histórico do Ensino Fundamental e Boletins)',
                    style: t.bodySmall?.copyWith(fontSize: 11)),
                Text('• Pasta 2: Documentos Civis (Certidão de Nascimento via OCR, RG/CPF e Residência)',
                    style: t.bodySmall?.copyWith(fontSize: 11)),
                Text('• Pasta 3: Educação Especial & AEE (Laudo Neurológico pericial e metas do PEI 2026)',
                    style: t.bodySmall?.copyWith(fontSize: 11)),
                Text('• Pasta 4: Saúde e Termos (Atestado vacinal PNI e autorização de transporte escolar)',
                    style: t.bodySmall?.copyWith(fontSize: 11)),
                const SizedBox(height: 8),
                const Text('Situação Geral: APTO PARA TRANSFERÊNCIA OU CONTINUIDADE DE MATRÍCULA.',
                    style: TextStyle(fontWeight: FontWeight.w700, fontSize: 11, color: Cores.sucesso)),
              ],
            ),
          ),
        ],
      );
    }

    if (lower.contains('histórico') || lower.contains('historico') || lower.contains('boletim')) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('QUADRO DE RENDIMENTO POR COMPONENTE CURRICULAR', style: t.labelSmall?.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: Espaco.p),
          Table(
            border: TableBorder.all(color: const Color(0xFFCBD5E1)),
            columnWidths: const {0: FlexColumnWidth(3), 1: FlexColumnWidth(1.2), 2: FlexColumnWidth(1.5), 3: FlexColumnWidth(1.8)},
            children: const [
              TableRow(
                decoration: BoxDecoration(color: Color(0xFFF1F5F9)),
                children: [
                  Padding(padding: EdgeInsets.all(6), child: Text('Componente', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 11))),
                  Padding(padding: EdgeInsets.all(6), child: Text('Nota', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 11))),
                  Padding(padding: EdgeInsets.all(6), child: Text('Freq.', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 11))),
                  Padding(padding: EdgeInsets.all(6), child: Text('Situação', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 11))),
                ],
              ),
              TableRow(children: [
                Padding(padding: EdgeInsets.all(6), child: Text('Língua Portuguesa', style: TextStyle(fontSize: 11))),
                Padding(padding: EdgeInsets.all(6), child: Text('8,5', style: TextStyle(fontSize: 11))),
                Padding(padding: EdgeInsets.all(6), child: Text('95%', style: TextStyle(fontSize: 11))),
                Padding(padding: EdgeInsets.all(6), child: Text('Aprovado', style: TextStyle(fontSize: 11, color: Cores.sucesso))),
              ]),
              TableRow(children: [
                Padding(padding: EdgeInsets.all(6), child: Text('Matemática', style: TextStyle(fontSize: 11))),
                Padding(padding: EdgeInsets.all(6), child: Text('8,0', style: TextStyle(fontSize: 11))),
                Padding(padding: EdgeInsets.all(6), child: Text('92%', style: TextStyle(fontSize: 11))),
                Padding(padding: EdgeInsets.all(6), child: Text('Aprovado', style: TextStyle(fontSize: 11, color: Cores.sucesso))),
              ]),
              TableRow(children: [
                Padding(padding: EdgeInsets.all(6), child: Text('Ciências da Natureza', style: TextStyle(fontSize: 11))),
                Padding(padding: EdgeInsets.all(6), child: Text('7,8', style: TextStyle(fontSize: 11))),
                Padding(padding: EdgeInsets.all(6), child: Text('90%', style: TextStyle(fontSize: 11))),
                Padding(padding: EdgeInsets.all(6), child: Text('Aprovado', style: TextStyle(fontSize: 11, color: Cores.sucesso))),
              ]),
              TableRow(children: [
                Padding(padding: EdgeInsets.all(6), child: Text('História e Geografia', style: TextStyle(fontSize: 11))),
                Padding(padding: EdgeInsets.all(6), child: Text('9,0', style: TextStyle(fontSize: 11))),
                Padding(padding: EdgeInsets.all(6), child: Text('96%', style: TextStyle(fontSize: 11))),
                Padding(padding: EdgeInsets.all(6), child: Text('Aprovado', style: TextStyle(fontSize: 11, color: Cores.sucesso))),
              ]),
            ],
          ),
        ],
      );
    }

    if (lower.contains('laudo') || lower.contains('inclusão') || lower.contains('pei')) {
      final condicao = aluno.inclusao?.condicao.rotulo ?? 'Necessidade Específica';
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('DIAGNÓSTICO E DIRETRIZES DE INCLUSÃO', style: t.labelSmall?.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: Espaco.p),
          Container(
            padding: const EdgeInsets.all(Espaco.m),
            decoration: BoxDecoration(
              color: const Color(0xFFFAF5FF),
              borderRadius: BorderRadius.circular(Raio.p),
              border: Border.all(color: const Color(0xFFE9D5FF)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Classificação: CID-10 F84.0 / CID-11 6A02 ($condicao)',
                    style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12, color: Color(0xFF6B21A8))),
                const SizedBox(height: 4),
                const Text(
                  'Recomenda-se mediação pedagógica individualizada, adaptação curricular com pistas visuais e acompanhamento na Sala de Recursos Multifuncionais (AEE).',
                  style: TextStyle(fontSize: 11.5, height: 1.5, color: Color(0xFF3B0764)),
                ),
                const SizedBox(height: 4),
                const Text('Dr. Roberto Vasconcelos · CRM-SP 148.920 · Neuropediatria',
                    style: TextStyle(fontSize: 10.5, fontStyle: FontStyle.italic, color: Color(0xFF7E22CE))),
              ],
            ),
          ),
        ],
      );
    }

    return Text(
      'Certificamos e declaramos para os devidos fins de comprovação legal que o(a) aluno(a) supramencionado(a) '
      'está em dia com as exigências da Rede Municipal de Guararapes, com frequência regular apurada em ${Formato.porcento(aluno.frequencia)}.\n\n'
      'Documento emitido e autenticado digitalmente pelo sistema de registros escolares do município.',
      style: t.bodyMedium?.copyWith(height: 1.6, color: const Color(0xFF1E293B)),
      textAlign: TextAlign.justify,
    );
  }
}

class _LinhaCampo extends StatelessWidget {
  const _LinhaCampo({required this.rotulo, required this.valor});
  final String rotulo;
  final String valor;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 170,
          child: Text(rotulo, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 11, color: Color(0xFF64748B))),
        ),
        Expanded(
          child: Text(valor, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 11.5, color: Color(0xFF0F172A))),
        ),
      ],
    );
  }
}
