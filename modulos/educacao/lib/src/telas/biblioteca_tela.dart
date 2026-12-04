import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nucleo/nucleo.dart';
import 'package:nucleo_ui/nucleo_ui.dart';

import '../dados/apoio_aluno_demo.dart';
import '../dominio/apoio_aluno.dart';
import '../widgets/comum.dart';

/// 028 · Biblioteca escolar: empréstimo rápido por QR Code, acervo e avisos de atraso.
class BibliotecaTela extends ConsumerStatefulWidget {
  const BibliotecaTela({super.key});

  static const passos = [
    PassoAjuda(
      titulo: 'Biblioteca escolar',
      texto: 'Controle o acervo das escolas, registre empréstimos e devoluções com QR Code e avise as famílias automaticamente em caso de atraso.',
    ),
    PassoAjuda(alvo: 'emprestar', titulo: 'Empréstimo por QR', texto: 'Toque no botão principal para registrar um novo empréstimo lendo a etiqueta do livro e a carteirinha do aluno.'),
    PassoAjuda(alvo: 'modo', titulo: 'Acervo, Empréstimos e Atrasos', texto: 'Alterne rapidamente na cápsula fluida para cobrar devoluções pendentes.'),
  ];

  @override
  ConsumerState<BibliotecaTela> createState() => _BibliotecaTelaState();
}

class _BibliotecaTelaState extends ConsumerState<BibliotecaTela> {
  int _aba = 0;
  String _busca = '';

  @override
  Widget build(BuildContext context) {
    final dados = ref.watch(bibliotecaProvider);
    final hoje = ref.watch(hojeProvider);
    final q = _busca.trim().toLowerCase();

    final atrasados = dados.emprestimos.where((e) => e.atrasado).toList();
    final totalLivros = dados.acervo.fold(0, (a, l) => a + l.totalExemplares);
    final disponiveis = dados.acervo.fold(0, (a, l) => a + l.disponiveis);

    return TelaPadrao(
      titulo: 'Biblioteca escolar',
      subtitulo: 'Acervo das unidades, leitura por QR Code e controle de devoluções',
      passos: BibliotecaTela.passos,
      acoes: [
        AlvoAjuda(
          id: 'emprestar',
          child: FilledButton.icon(
            onPressed: () => _novoEmprestimoQr(context, dados.acervo, hoje),
            icon: const Icon(Icons.qr_code_scanner_rounded, size: 18),
            label: const Text('Emprestar por QR'),
          ),
        ),
      ],
      filhos: [
        Grade(
          filhos: [
            CartaoIndicador(rotulo: 'Exemplares no acervo', valor: Formato.inteiro(totalLivros), detalhe: '$disponiveis disponíveis agora', icone: Icons.local_library_outlined, cor: Cores.primaria),
            CartaoIndicador(rotulo: 'Empréstimos ativos', valor: '${dados.emprestimos.where((e) => !e.devolvido).length}', detalhe: 'com prazo definido', icone: Icons.book_outlined, cor: Cores.info),
            CartaoIndicador(rotulo: 'Em atraso', valor: '${atrasados.length}', detalhe: 'aviso no app da família', icone: Icons.notification_important_outlined, cor: atrasados.isNotEmpty ? Cores.perigo : Cores.sucesso),
          ],
        ),
        AlvoAjuda(
          id: 'modo',
          child: SeletorCapsulaFluida<int>(
            valorSelecionado: _aba,
            itens: [
              ItemCapsula(valor: 0, rotulo: 'Acervo Escolar', icone: Icons.menu_book_outlined, badge: '${dados.acervo.length}'),
              ItemCapsula(valor: 1, rotulo: 'Empréstimos', icone: Icons.swap_horiz_rounded, badge: '${dados.emprestimos.length}'),
              ItemCapsula(valor: 2, rotulo: 'Em Atraso', icone: Icons.schedule_rounded, badge: '${atrasados.length}', corBadge: Cores.perigo),
            ],
            aoMudar: (v) => setState(() => _aba = v),
          ),
        ),
        BarraFiltros(
          dica: 'Buscar título, autor, escola ou aluno',
          aoBuscar: (v) => setState(() => _busca = v),
          aoExportarExcel: () => _exportar(context, dados.acervo),
          aoExportarPdf: () => _exportar(context, dados.acervo),
        ),
        if (_aba == 0)
          ListaCartoes<LivroAcervo>(
            itens: [
              for (final l in dados.acervo)
                if (q.isEmpty || l.titulo.toLowerCase().contains(q) || l.autor.toLowerCase().contains(q)) l,
            ],
            cartao: (l) => CartaoItem(
              inicio: Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(color: Cores.primariaSuave, borderRadius: BorderRadius.circular(Raio.m)),
                child: const Icon(Icons.auto_stories_rounded, color: Cores.primaria),
              ),
              titulo: l.titulo,
              subtitulo: '${l.autor} · ${l.categoria} · ${l.escolaNome}',
              etiquetas: [
                Etiqueta(l.codigo, cor: Cores.primaria),
                Etiqueta('${l.disponiveis}/${l.totalExemplares} disponíveis', cor: Cores.sucesso),
                Etiqueta('${l.emprestimosMes} empréstimos/mês', cor: Cores.info),
              ],
            ),
          )
        else
          ListaCartoes<EmprestimoBiblioteca>(
            itens: [
              for (final e in (_aba == 2 ? atrasados : dados.emprestimos))
                if (q.isEmpty || e.alunoNome.toLowerCase().contains(q) || e.livroTitulo.toLowerCase().contains(q)) e,
            ],
            vazio: const EstadoVazio(titulo: 'Sem pendências', texto: 'Nenhum empréstimo nesta situação.'),
            cartao: (e) => CartaoItem(
              inicio: Iniciais(e.alunoNome, cor: e.atrasado ? Cores.perigo : (e.devolvido ? Cores.sucesso : Cores.info)),
              titulo: '${e.livroTitulo} · ${e.alunoNome}',
              subtitulo: '${e.escolaNome} · Devolução prevista: ${Formato.data(e.dataPrevista)}',
              alerta: e.atrasado ? (texto: '${e.diasAtraso}d de atraso', cor: Cores.perigo) : null,
              explicacaoAlerta: 'Prazo ultrapassado. Notifique o responsável pelo app da família.',
              etiquetas: [
                Etiqueta(e.protocolo, cor: Cores.primaria),
                if (e.devolvido) const Etiqueta('Devolvido', cor: Cores.sucesso) else if (e.avisoEnviado) const Etiqueta('Família avisada', cor: Cores.info),
              ],
              direita: e.devolvido
                  ? null
                  : Wrap(
                      spacing: Espaco.p,
                      children: [
                        if (e.atrasado && !e.avisoEnviado)
                          OutlinedButton(
                            onPressed: () {
                              ref.read(bibliotecaProvider.notifier).avisarFamilia(e.id);
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text('Aviso de devolução enviado para o app da família de ${e.alunoNome}.')),
                              );
                            },
                            child: const Text('Avisar família'),
                          ),
                        FilledButton(
                          onPressed: () => ref.read(bibliotecaProvider.notifier).registrarDevolucao(e.id),
                          child: const Text('Devolver'),
                        ),
                      ],
                    ),
            ),
          ),
      ],
    );
  }

  Future<void> _novoEmprestimoQr(BuildContext context, List<LivroAcervo> acervo, DateTime hoje) async {
    var livro = acervo.first;
    final alunoCtrl = TextEditingController(text: 'Alice Almeida Barbosa');
    await mostrarModal<void>(
      context,
      titulo: 'Empréstimo de Livro por QR Code',
      subtitulo: 'Escaneie a etiqueta do exemplar e a carteirinha do estudante',
      conteudo: (ctx) => StatefulBuilder(
        builder: (ctx, setM) => Column(
          children: [
            DropdownButtonFormField<LivroAcervo>(
              initialValue: livro,
              decoration: const InputDecoration(labelText: 'Exemplar lido (QR Code)'),
              items: [for (final l in acervo) DropdownMenuItem(value: l, child: Text('${l.codigo} · ${l.titulo}'))],
              onChanged: (v) => setM(() => livro = v ?? livro),
            ),
            const SizedBox(height: Espaco.m),
            TextField(controller: alunoCtrl, decoration: const InputDecoration(labelText: 'Aluno (Carteirinha QR)')),
          ],
        ),
      ),
      acoes: (ctx) => [
        TextButton(onPressed: () => Navigator.of(ctx).pop(), child: const Text('Cancelar')),
        FilledButton(
          onPressed: () {
            final proto = 'BIB-${hoje.year}-${200 + ref.read(bibliotecaProvider).emprestimos.length}';
            final emp = EmprestimoBiblioteca(
              id: 'b-${DateTime.now().millisecondsSinceEpoch}',
              protocolo: proto,
              livroTitulo: livro.titulo,
              alunoNome: alunoCtrl.text.trim().isEmpty ? 'Alice Almeida Barbosa' : alunoCtrl.text.trim(),
              escolaNome: livro.escolaNome,
              dataEmprestimo: hoje,
              dataPrevista: hoje.add(const Duration(days: 7)),
              diasAtraso: 0,
              avisoEnviado: false,
              devolvido: false,
            );
            ref.read(bibliotecaProvider.notifier).novoEmprestimo(emp);
            Navigator.of(ctx).pop();
            mostrarComprovanteOficialModal(
              context,
              titulo: 'Comprovante de Empréstimo · Biblioteca',
              subtitulo: '$proto · Prazo de 7 dias',
              codigoValidacao: proto,
              campos: [
                (rotulo: 'Livro', valor: emp.livroTitulo),
                (rotulo: 'Estudante', valor: emp.alunoNome),
                (rotulo: 'Retirada', valor: Formato.data(hoje)),
                (rotulo: 'Devolução prevista', valor: Formato.data(emp.dataPrevista)),
              ],
            );
          },
          child: const Text('Confirmar empréstimo'),
        ),
      ],
    );
    alunoCtrl.dispose();
  }

  void _exportar(BuildContext context, List<LivroAcervo> acervo) {
    mostrarPreviaExportacaoModal(
      context,
      titulo: 'Acervo das Bibliotecas Escolares',
      subtitulo: '${acervo.length} títulos cadastrados',
      colunas: const ['Código', 'Título', 'Autor', 'Escola', 'Disponíveis'],
      linhas: [
        for (final l in acervo) [l.codigo, l.titulo, l.autor, l.escolaNome, '${l.disponiveis}/${l.totalExemplares}'],
      ],
    );
  }
}
