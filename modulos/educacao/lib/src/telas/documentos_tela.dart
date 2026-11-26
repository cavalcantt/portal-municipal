import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nucleo_ui/nucleo_ui.dart';

import '../dados/providers.dart';
import '../dominio/documento.dart';
import '../dominio/modelos.dart';
import '../dominio/rede.dart';
import '../widgets/comum.dart';
import '../widgets/previa_documento_modal.dart';

/// Tela de emissão e validação de documentos escolares oficiais com QR Code.
class DocumentosTela extends ConsumerStatefulWidget {
  const DocumentosTela({super.key});

  static const passos = [
    PassoAjuda(
      titulo: 'Documentos escolares digitais',
      texto: 'Emissão ágil de declarações de matrícula, frequência e guias de transferência. '
          'Todos os documentos contam com QR Code e autenticação digital para validação pública.',
    ),
    PassoAjuda(
      alvo: 'indicadores',
      titulo: 'Indicadores de expedição',
      texto: 'Acompanhe o volume de documentos emitidos, solicitações de transferência '
          'e tempo de atendimento da secretaria escolar.',
    ),
    PassoAjuda(
      alvo: 'filtros',
      titulo: 'Filtros e busca de alunos',
      texto: 'Localize rapidamente o aluno pelo nome, CPF ou responsável para emitir '
          'o documento solicitado sem preenchimento manual.',
    ),
    PassoAjuda(
      alvo: 'lista',
      titulo: 'Emissão com validação por QR Code',
      texto: 'Toque no documento desejado para abrir a prévia oficial com leitura pedagógica '
          'do sistema antes de imprimir ou enviar o arquivo digital à família.',
    ),
  ];

  @override
  ConsumerState<DocumentosTela> createState() => _DocumentosTelaState();
}

class _DocumentosTelaState extends ConsumerState<DocumentosTela> {
  String _busca = '';
  int _rapido = 0;
  String _ordenacao = 'Nome (A-Z)';
  Map<String, Set<String>> _multi = {};

  @override
  Widget build(BuildContext context) {
    final rede = ref.watch(redeProvider);
    final escolas = [for (final e in rede.escolas) e.nome]..sort();

    final rapidos = [
      (rotulo: 'Todos os alunos', filtro: (Aluno _) => true),
      (rotulo: 'Ensino Fundamental', filtro: (Aluno a) => a.media != null),
      (rotulo: 'Educação Infantil', filtro: (Aluno a) => a.media == null),
      (rotulo: 'Bolsa Família', filtro: (Aluno a) => a.bolsaFamilia),
    ];

    final busca = _busca.toLowerCase();
    final soEscolas = _multi['Escola'] ?? const <String>{};

    final filtrados = [
      for (final a in rede.alunos)
        if (rapidos[_rapido].filtro(a) &&
            (soEscolas.isEmpty || soEscolas.contains(rede.escola(a.escolaId).nome)) &&
            (busca.isEmpty ||
                a.nome.toLowerCase().contains(busca) ||
                a.codigo.toLowerCase().contains(busca) ||
                a.responsavel.toLowerCase().contains(busca) ||
                rede.escola(a.escolaId).nome.toLowerCase().contains(busca)))
          a,
    ];

    switch (_ordenacao) {
      case 'Nome (Z-A)':
        filtrados.sort((a, b) => b.nome.compareTo(a.nome));
      case 'Código (RA)':
        filtrados.sort((a, b) => a.codigo.compareTo(b.codigo));
      case 'Data de nascimento':
        filtrados.sort((a, b) => b.nascimento.compareTo(a.nascimento));
      case 'Frequência':
        filtrados.sort((a, b) => b.frequencia.compareTo(a.frequencia));
      case 'Nome (A-Z)':
      default:
        filtrados.sort((a, b) => a.nome.compareTo(b.nome));
    }

    return TelaPadrao(
      titulo: 'Documentos escolares',
      subtitulo: 'Declarações e transferências com QR Code · ${rede.alunos.length} alunos',
      passos: DocumentosTela.passos,
      filhos: [
        const AlvoAjuda(
          id: 'indicadores',
          child: Grade(
            filhos: [
              CartaoIndicador(
                rotulo: 'Documentos gerados hoje',
                valor: '48',
                detalhe: 'expedição 100% digital',
                icone: Icons.description_outlined,
                cor: Cores.primaria,
              ),
              CartaoIndicador(
                rotulo: 'Declarações de matrícula',
                valor: '35',
                detalhe: 'para transporte e programas',
                icone: Icons.verified_outlined,
                cor: Cores.sucesso,
              ),
              CartaoIndicador(
                rotulo: 'Guias de transferência',
                valor: '6',
                detalhe: 'prazo legal de 30 dias',
                icone: Icons.swap_horiz_rounded,
                cor: Cores.info,
              ),
              CartaoIndicador(
                rotulo: 'Validação por QR Code',
                valor: '100%',
                detalhe: 'anti-fraude documental',
                icone: Icons.qr_code_scanner_rounded,
                cor: Cores.sucesso,
              ),
            ],
          ),
        ),
        AlvoAjuda(
          id: 'filtros',
          child: BarraFiltros(
            dica: 'Buscar aluno pelo código (RA), nome ou escola',
            aoBuscar: (v) => setState(() => _busca = v),
            hoje: rede.hoje,
            rapidos: [for (final r in rapidos) FiltroRapido(r.rotulo)],
            rapidoAtual: _rapido,
            aoMudarRapido: (i) => setState(() => _rapido = i),
            grupos: [GrupoFiltro('Escola', escolas)],
            selecionados: _multi,
            aoMudarSelecionados: (m) => setState(() => _multi = m),
            opcoesOrdenacao: const [
              'Nome (A-Z)',
              'Nome (Z-A)',
              'Código (RA)',
              'Data de nascimento',
              'Frequência',
            ],
            ordenacaoAtual: _ordenacao,
            aoMudarOrdenacao: (o) => setState(() => _ordenacao = o),
            aoExportarExcel: () => _exportarDocumentos(context, filtrados, rede, formato: 'Excel (CSV)'),
            aoExportarPdf: () => _exportarDocumentos(context, filtrados, rede, formato: 'PDF'),
          ),
        ),
        AlvoAjuda(
          id: 'lista',
          child: ListaCartoes<Aluno>(
            itens: filtrados,
            vazio: const EstadoVazio(
              titulo: 'Nenhum aluno encontrado',
              texto: 'Ajuste os filtros de pesquisa.',
              icone: Icons.search_off_rounded,
            ),
            cartao: (a) => CartaoItem(
              inicio: Iniciais(a.nome),
              titulo: '${a.codigo} · ${a.nome}',
              subtitulo: '${rede.turma(a.turmaId).nome} · ${rede.escola(a.escolaId).nome} · Resp.: ${a.responsavel}',
              etiquetas: [
                Etiqueta('Frequência: ${Formato.porcento(a.frequencia)}', cor: corFrequencia(a.frequencia)),
                if (a.bolsaFamilia) const Etiqueta('Bolsa Família', cor: Cores.alerta),
                if (a.transporte) const Etiqueta('Transporte escolar', cor: Cores.info),
              ],
              detalhe: const Text(
                'Prontuário com documentação validada e apto para emissão de certidões e declarações.',
                style: TextStyle(fontSize: 12, color: Cores.textoFraco),
              ),
              direita: Wrap(
                spacing: Espaco.p,
                runSpacing: Espaco.xs,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  OutlinedButton.icon(
                    onPressed: () {
                      final doc = gerarDocumentoEscolar(
                        aluno: a,
                        rede: rede,
                        tipo: TipoDocumentoEscolar.declaracaoMatricula,
                      );
                      mostrarPreviaDocumentoModal(context, documento: doc);
                    },
                    icon: const Icon(Icons.description_outlined, size: 16),
                    label: const Text('Matrícula'),
                  ),
                  FilledButton.tonalIcon(
                    onPressed: () {
                      final doc = gerarDocumentoEscolar(
                        aluno: a,
                        rede: rede,
                        tipo: TipoDocumentoEscolar.declaracaoTransferencia,
                        finalidade: 'Transferência para outra rede escolar',
                      );
                      mostrarPreviaDocumentoModal(context, documento: doc);
                    },
                    icon: const Icon(Icons.swap_horiz_rounded, size: 16),
                    label: const Text('Transferência'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  void _exportarDocumentos(
    BuildContext context,
    List<Aluno> lista,
    RedeEducacao rede, {
    required String formato,
  }) {
    final infantil = lista.where((a) => a.media == null).length;
    final fundamental = lista.length - infantil;
    mostrarPreviaExportacaoModal(
      context,
      titulo: 'Documentos Escolares - Registros de Alunos',
      subtitulo: 'Alunos aptos para expedição de declarações (${lista.length} registros) · Formato: $formato',
      colunas: const [
        'Código (RA)',
        'Aluno',
        'Nascimento',
        'Turma',
        'Escola',
        'Responsável',
        'Frequência',
        'Bolsa Família',
        'Transporte',
      ],
      linhas: [
        for (final a in lista)
          [
            a.codigo,
            a.nome,
            Formato.data(a.nascimento),
            rede.turma(a.turmaId).nome,
            rede.escola(a.escolaId).nome,
            a.responsavel,
            Formato.porcento(a.frequencia),
            a.bolsaFamilia ? 'Sim' : 'Não',
            a.transporte ? 'Sim' : 'Não',
          ],
      ],
      leituraResumo: 'Total de $infantil alunos na Educação Infantil e $fundamental no Ensino Fundamental aptos à emissão.',
      aoBaixarExcel: () {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Planilha Excel de Documentos Escolares gerada com sucesso.')),
        );
      },
      aoBaixarPdf: () {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Relatório PDF de Documentos Escolares baixado com sucesso.')),
        );
      },
    );
  }
}
