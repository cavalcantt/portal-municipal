import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nucleo_ui/nucleo_ui.dart';

import '../dados/comunidade_dados_demo.dart';
import '../dominio/comunidade_dados.dart';

/// 037 · Central de Relatórios com pastas de fichário (WITH ROUND CORNERS), leitura por IA e prévia antes de imprimir.
class RelatoriosTela extends ConsumerStatefulWidget {
  const RelatoriosTela({super.key});

  static const passos = [
    PassoAjuda(
      titulo: 'Relatórios da rede com leitura por IA',
      texto: 'Todo relatório abre primeiro uma prévia em tela com resumo inteligente ("leitura do relatório") antes de gerar PDF ou Excel.',
    ),
    PassoAjuda(alvo: 'pastas', titulo: 'Pastas temáticas', texto: 'Navegue pelas abas em formato de pasta com cantos arredondados.'),
    PassoAjuda(alvo: 'lista', titulo: 'Abrir prévia', texto: 'Toque em qualquer relatório para visualizar os dados e baixar em PDF ou Excel (CSV).'),
  ];

  @override
  ConsumerState<RelatoriosTela> createState() => _RelatoriosTelaState();
}

class _RelatoriosTelaState extends ConsumerState<RelatoriosTela> {
  int _pasta = 0;
  String _busca = '';

  static const _pastas = ['Todas', 'Gerenciais', 'Pedagógicos', 'Pessoas & RH', 'Apoio & Censo'];

  @override
  Widget build(BuildContext context) {
    final modelos = ref.watch(relatoriosProvider);
    final pastaAtual = _pastas[_pasta];
    final q = _busca.trim().toLowerCase();

    final filtrados = [
      for (final m in modelos)
        if ((pastaAtual == 'Todas' || m.pasta == pastaAtual) &&
            (q.isEmpty || m.titulo.toLowerCase().contains(q) || m.subtitulo.toLowerCase().contains(q)))
          m,
    ];

    int conta(String p) => p == 'Todas' ? modelos.length : modelos.where((m) => m.pasta == p).length;

    return TelaPadrao(
      titulo: 'Relatórios oficiais',
      subtitulo: 'Central unificada com prévia obrigatória em tela e leitura inteligente dos números',
      passos: RelatoriosTela.passos,
      filhos: [
        const BlocoLeituraIA(
          resumo: 'Os relatórios combinam base unificada de matrículas, frequência, Ficha 100 e VAAR sem necessidade de redigitação entre setores.',
          nivel: NivelLeituraIA.info,
          pontosChave: ['Exportação Excel (CSV) e PDF padronizada', 'Prévia com leitura resumida antes da impressão'],
        ),
        AlvoAjuda(
          id: 'pastas',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AbasPastaFichario(
                alturaAba: 44,
                corFundoAtivo: Cores.superficie,
                corLinhaBase: const Color(0xFFCBD5E1),
                indiceSelecionado: _pasta,
                aoSelecionar: (i) => setState(() => _pasta = i),
                itens: [
                  for (final (i, p) in _pastas.indexed)
                    ItemAbaPasta(
                      titulo: p,
                      quantidade: conta(p),
                      cor: i == 0 ? Cores.primaria : Cores.info,
                      icone: IconePasta3D(
                        tamanho: 22,
                        cor: i == 0 ? CorPasta3D.azul : (i.isEven ? CorPasta3D.verde : CorPasta3D.amarela),
                      ),
                    ),
                ],
              ),
              Container(
                padding: const EdgeInsets.all(Espaco.g),
                decoration: const BoxDecoration(
                  color: Cores.superficie,
                  borderRadius: BorderRadius.only(bottomLeft: Radius.circular(Raio.g), bottomRight: Radius.circular(Raio.g)),
                  boxShadow: Sombras.leve,
                ),
                child: BarraFiltros(
                  dica: 'Buscar relatório por nome ou código',
                  aoBuscar: (v) => setState(() => _busca = v),
                ),
              ),
            ],
          ),
        ),
        AlvoAjuda(
          id: 'lista',
          child: ListaCartoes<ModeloRelatorioRede>(
            itens: filtrados,
            vazio: const EstadoVazio(titulo: 'Nenhum relatório encontrado', texto: 'Troque a pasta ou limpe a busca.'),
            cartao: (m) => CartaoItem(
              inicio: Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(color: Cores.primariaSuave, borderRadius: BorderRadius.circular(Raio.m)),
                child: const Icon(Icons.summarize_outlined, color: Cores.primaria),
              ),
              titulo: m.titulo,
              subtitulo: '${m.codigo} · ${m.pasta} · ${m.subtitulo}\nIA: ${m.leituraIA}',
              etiquetas: [Etiqueta('${Formato.plural(m.linhas.length, 'linha')} na amostra', cor: Cores.info)],
              direita: FilledButton.icon(
                onPressed: () => mostrarPreviaExportacaoModal(
                  context,
                  titulo: m.titulo,
                  subtitulo: '${m.codigo} · ${m.subtitulo}',
                  colunas: m.colunas,
                  linhas: m.linhas,
                  leituraResumo: m.leituraIA,
                  aoBaixarExcel: () => ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Planilha CSV gerada: ${m.codigo}.csv')),
                  ),
                  aoBaixarPdf: () => ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('PDF oficial gerado: ${m.codigo}.pdf')),
                  ),
                ),
                icon: const Icon(Icons.visibility_outlined, size: 18),
                label: const Text('Abrir prévia'),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
