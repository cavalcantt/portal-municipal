import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nucleo/nucleo.dart';
import 'package:nucleo_ui/nucleo_ui.dart';

import '../dados/pessoas_demo.dart';
import '../dominio/pessoas_rh.dart';

/// 024 · Formação continuada: trilhas formativas dos profissionais e certificados com QR Code.
class FormacaoTela extends ConsumerStatefulWidget {
  const FormacaoTela({super.key});

  static const passos = [
    PassoAjuda(
      titulo: 'Formação continuada',
      texto: 'Gerencie capacitações, cursos HTPC e trilhas da rede com emissão automática de certificados validados por QR Code.',
    ),
    PassoAjuda(alvo: 'resumo', titulo: 'Adesão na rede', texto: 'Acompanhe o percentual de conclusão e total de horas formativas certificadas.'),
    PassoAjuda(alvo: 'cursos', titulo: 'Cursos e certificados QR', texto: 'Emita a prévia do certificado digital com chave criptográfica em qualquer curso da lista.'),
  ];

  @override
  ConsumerState<FormacaoTela> createState() => _FormacaoTelaState();
}

class _FormacaoTelaState extends ConsumerState<FormacaoTela> {
  String _busca = '';

  @override
  Widget build(BuildContext context) {
    final cursos = ref.watch(formacaoProvider);
    final hoje = ref.watch(hojeProvider);
    final q = _busca.trim().toLowerCase();
    final filtrados = [
      for (final c in cursos)
        if (q.isEmpty || c.titulo.toLowerCase().contains(q) || c.trilha.toLowerCase().contains(q)) c,
    ];

    final totalInscritos = cursos.fold(0, (a, c) => a + c.inscritos);
    final totalConcluintes = cursos.fold(0, (a, c) => a + c.concluintes);
    final taxa = totalInscritos == 0 ? 0.0 : totalConcluintes / totalInscritos;

    return TelaPadrao(
      titulo: 'Formação continuada',
      subtitulo: 'Trilhas pedagógicas, horas HTPC e certificação digital com QR Code',
      passos: FormacaoTela.passos,
      acoes: [
        FilledButton.icon(
          onPressed: () => _novoCurso(context, hoje),
          icon: const Icon(Icons.add_rounded, size: 18),
          label: const Text('Novo curso'),
        ),
      ],
      filhos: [
        AlvoAjuda(
          id: 'resumo',
          child: CartaoDestaque3D(
            titulo: 'Adesão à Formação Continuada em ${hoje.year}',
            subtitulo: '$totalConcluintes de $totalInscritos profissionais concluintes com certificado validado para evolução na carreira.',
            metrica: '${Formato.porcento(taxa, casas: 0)} de conclusão',
            variacao: '↑ ${cursos.fold(0, (a, c) => a + c.cargaHoraria)}h ofertadas',
            emblema: Medidor3D(valor: taxa, rotulo: 'Conclusão', cor: Cores.sucesso, tamanho: 96),
          ),
        ),
        BarraFiltros(
          dica: 'Buscar curso, trilha ou ministrante',
          aoBuscar: (v) => setState(() => _busca = v),
          aoExportarExcel: () => _exportar(context, filtrados),
          aoExportarPdf: () => _exportar(context, filtrados),
        ),
        AlvoAjuda(
          id: 'cursos',
          child: ListaCartoes<CursoFormacao>(
            itens: filtrados,
            vazio: const EstadoVazio(titulo: 'Nenhum curso encontrado', texto: 'Cadastre uma nova capacitação no botão superior.'),
            cartao: (c) => CartaoItem(
              inicio: const Emblema3D(assetNome: 'modulo_educacao.png', iconeFallback: Icons.school_rounded, tamanho: 46, flutuar: false),
              titulo: c.titulo,
              subtitulo: '${c.codigo} · ${c.ministrante} · ${c.modalidade} · Início ${Formato.diaMes(c.dataInicio)}',
              etiquetas: [
                Etiqueta(c.trilha, cor: Cores.primaria),
                Etiqueta('${c.cargaHoraria} horas', cor: Cores.inclusao),
                Etiqueta('${c.concluintes}/${c.inscritos} concluintes', cor: Cores.sucesso),
              ],
              direita: FilledButton.icon(
                onPressed: () => _emitirCertificado(context, c, hoje),
                icon: const Icon(Icons.workspace_premium_outlined, size: 18),
                label: const Text('Certificado QR'),
              ),
            ),
          ),
        ),
      ],
    );
  }

  void _emitirCertificado(BuildContext context, CursoFormacao c, DateTime hoje) {
    mostrarComprovanteOficialModal(
      context,
      titulo: 'Certificado de Formação Continuada',
      subtitulo: '${c.codigo} · Carga horária: ${c.cargaHoraria} horas',
      codigoValidacao: 'CERT-${c.codigo}-${hoje.year}',
      campos: [
        (rotulo: 'Curso / Trilha', valor: '${c.titulo} (${c.trilha})'),
        (rotulo: 'Carga Horária', valor: '${c.cargaHoraria} horas registradas para evolução funcional'),
        (rotulo: 'Formador(a)', valor: c.ministrante),
        (rotulo: 'Conclusão na rede', valor: '${c.concluintes} profissionais certificados'),
      ],
      resumoIA: 'Certificado computado automaticamente na pontuação do docente para o próximo ciclo de atribuição.',
    );
  }

  Future<void> _novoCurso(BuildContext context, DateTime hoje) async {
    final tituloCtrl = TextEditingController();
    final minCtrl = TextEditingController();
    await mostrarCadastroEmPassos(
      context,
      titulo: 'Nova formação continuada',
      preenchimentoRapido: () {
        tituloCtrl.text = 'Metodologias Ativas e Recomposição das Aprendizagens';
        minCtrl.text = 'Instituto EducaIn · 30h';
      },
      passos: [
        PassoCadastro(
          titulo: 'Dados do curso',
          construir: (_) => Column(
            children: [
              TextField(controller: tituloCtrl, decoration: const InputDecoration(labelText: 'Título do curso')),
              const SizedBox(height: Espaco.m),
              TextField(controller: minCtrl, decoration: const InputDecoration(labelText: 'Ministrante')),
            ],
          ),
        ),
      ],
      aoConcluir: () async {
        ref.read(formacaoProvider.notifier).adicionar(
              CursoFormacao(
                id: 'cur-${DateTime.now().millisecondsSinceEpoch}',
                codigo: 'FOR-${hoje.year}-0${ref.read(formacaoProvider).length + 1}',
                titulo: tituloCtrl.text.trim().isEmpty ? 'Oficina de Inovação Escolar' : tituloCtrl.text.trim(),
                trilha: 'Gestão & Prática',
                cargaHoraria: 30,
                ministrante: minCtrl.text.trim().isEmpty ? 'Equipe Pedagógica' : minCtrl.text.trim(),
                dataInicio: hoje,
                inscritos: 40,
                concluintes: 0,
                modalidade: 'Híbrido',
              ),
            );
      },
    );
    tituloCtrl.dispose();
    minCtrl.dispose();
  }

  void _exportar(BuildContext context, List<CursoFormacao> lista) {
    mostrarPreviaExportacaoModal(
      context,
      titulo: 'Cursos de Formação Continuada',
      subtitulo: '${lista.length} cursos',
      colunas: const ['Código', 'Curso', 'Trilha', 'Carga Horária', 'Concluintes'],
      linhas: [
        for (final c in lista) [c.codigo, c.titulo, c.trilha, '${c.cargaHoraria}h', '${c.concluintes}/${c.inscritos}'],
      ],
    );
  }
}
