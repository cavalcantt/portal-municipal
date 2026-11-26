import 'package:flutter/material.dart';
import 'package:nucleo_ui/nucleo_ui.dart';

import '../dominio/frequencia.dart';

/// Modal para realizar ou editar o lançamento da frequência diária da turma.
Future<void> mostrarLancarChamadaModal(
  BuildContext context, {
  required ResumoFrequenciaTurma resumo,
  required DateTime data,
  required void Function(List<PresencaAluno> presencas) onSalvar,
}) {
  return mostrarModal(
    context,
    titulo: 'Lançar chamada diária',
    subtitulo: '${resumo.turma.nome} · ${resumo.escola.nome} · ${Formato.data(data)}',
    conteudo: (ctx) => _ConteudoLancarChamada(resumo: resumo, onSalvar: onSalvar),
  );
}

class _ConteudoLancarChamada extends StatefulWidget {
  const _ConteudoLancarChamada({required this.resumo, required this.onSalvar});

  final ResumoFrequenciaTurma resumo;
  final void Function(List<PresencaAluno>) onSalvar;

  @override
  State<_ConteudoLancarChamada> createState() => _ConteudoLancarChamadaState();
}

class _ConteudoLancarChamadaState extends State<_ConteudoLancarChamada> {
  late List<PresencaAluno> _presencas;

  @override
  void initState() {
    super.initState();
    final chamada = widget.resumo.ultimaChamada;
    if (chamada != null && chamada.presencas.isNotEmpty) {
      _presencas = [...chamada.presencas];
    } else {
      _presencas = [
        for (var i = 1; i <= widget.resumo.totalMatriculados; i++)
          PresencaAluno(
            alunoId: 'aluno-$i',
            nomeAluno: 'Aluno $i (${widget.resumo.turma.nome})',
            tipo: TipoPresenca.presente,
          ),
      ];
    }
  }

  void _marcarTodos(TipoPresenca tipo) {
    setState(() {
      _presencas = [
        for (final p in _presencas) p.copyWith(tipo: tipo),
      ];
    });
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final totalPresentes = _presencas.where((p) => p.tipo == TipoPresenca.presente).length;
    final totalAusentes = _presencas.where((p) => p.tipo == TipoPresenca.falta).length;
    final totalJustificadas = _presencas.where((p) => p.tipo == TipoPresenca.faltaJustificada).length;

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Barra de ações em lote
          Container(
            padding: const EdgeInsets.all(Espaco.m),
            decoration: BoxDecoration(
              color: Cores.fundo,
              borderRadius: BorderRadius.circular(Raio.m),
            ),
            child: Wrap(
              spacing: Espaco.m,
              runSpacing: Espaco.p,
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Etiqueta('$totalPresentes presentes', cor: Cores.sucesso),
                    const SizedBox(width: Espaco.p),
                    Etiqueta('$totalAusentes faltas', cor: Cores.perigo),
                    const SizedBox(width: Espaco.p),
                    Etiqueta('$totalJustificadas justificadas', cor: Cores.info),
                  ],
                ),
                Wrap(
                  spacing: Espaco.p,
                  children: [
                    OutlinedButton.icon(
                      onPressed: () => _marcarTodos(TipoPresenca.presente),
                      icon: const Icon(Icons.done_all_rounded, size: 16),
                      label: const Text('Todos presentes'),
                    ),
                    OutlinedButton.icon(
                      onPressed: () => _marcarTodos(TipoPresenca.falta),
                      icon: const Icon(Icons.remove_circle_outline_rounded, size: 16),
                      label: const Text('Todos ausentes'),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: Espaco.g),

          Text('Lista de chamada da turma', style: t.titleMedium),
          const SizedBox(height: Espaco.p),

          for (final (i, item) in _presencas.indexed) ...[
            Padding(
              padding: const EdgeInsets.symmetric(vertical: Espaco.xs),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: Espaco.m, vertical: Espaco.p),
                decoration: BoxDecoration(
                  color: Cores.superficie,
                  borderRadius: BorderRadius.circular(Raio.p),
                  border: Border.all(color: Cores.borda),
                ),
                child: Row(
                  children: [
                    Text('${i + 1}.', style: t.bodySmall?.copyWith(fontWeight: FontWeight.w700)),
                    const SizedBox(width: Espaco.m),
                    Expanded(
                      child: Text(item.nomeAluno, style: t.bodyMedium?.copyWith(fontWeight: FontWeight.w600)),
                    ),
                    _SeletorPresencaItem(
                      tipoAtual: item.tipo,
                      aoMudar: (novoTipo) {
                        setState(() {
                          _presencas[i] = item.copyWith(tipo: novoTipo);
                        });
                      },
                    ),
                  ],
                ),
              ),
            ),
          ],

          const SizedBox(height: Espaco.g),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Cancelar'),
              ),
              const SizedBox(width: Espaco.m),
              FilledButton.icon(
                onPressed: () {
                  widget.onSalvar(_presencas);
                  Navigator.of(context).pop();
                },
                icon: const Icon(Icons.check_circle_outline_rounded, size: 18),
                label: const Text('Salvar frequência'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Seletor fluido e tátil de presença individual (Presente, Falta, Justificada).
class _SeletorPresencaItem extends StatelessWidget {
  const _SeletorPresencaItem({
    required this.tipoAtual,
    required this.aoMudar,
  });

  final TipoPresenca tipoAtual;
  final ValueChanged<TipoPresenca> aoMudar;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: const Color(0xFFF1F5F9),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildBotao(
            tipo: TipoPresenca.presente,
            letra: 'P',
            tooltip: 'Presente',
            corAtiva: Cores.sucesso,
          ),
          const SizedBox(width: 3),
          _buildBotao(
            tipo: TipoPresenca.falta,
            letra: 'F',
            tooltip: 'Falta',
            corAtiva: Cores.perigo,
          ),
          const SizedBox(width: 3),
          _buildBotao(
            tipo: TipoPresenca.faltaJustificada,
            letra: 'J',
            tooltip: 'Falta Justificada',
            corAtiva: Cores.alerta,
          ),
        ],
      ),
    );
  }

  Widget _buildBotao({
    required TipoPresenca tipo,
    required String letra,
    required String tooltip,
    required Color corAtiva,
  }) {
    final ativo = tipoAtual == tipo;

    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: () => aoMudar(tipo),
        borderRadius: BorderRadius.circular(16),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          curve: Curves.easeOutCubic,
          width: 32,
          height: 30,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: ativo ? corAtiva : Colors.transparent,
            borderRadius: BorderRadius.circular(16),
            boxShadow: ativo
                ? [
                    BoxShadow(
                      color: corAtiva.withValues(alpha: 0.35),
                      blurRadius: 6,
                      offset: const Offset(0, 2),
                    ),
                  ]
                : null,
          ),
          child: Text(
            letra,
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w800,
              color: ativo ? Colors.white : const Color(0xFF64748B),
            ),
          ),
        ),
      ),
    );
  }
}
