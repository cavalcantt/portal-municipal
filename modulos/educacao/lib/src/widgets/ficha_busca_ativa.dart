import 'package:flutter/material.dart';
import 'package:nucleo_ui/nucleo_ui.dart';

import '../dominio/evasao.dart';
import 'comum.dart';

/// Modal para registrar e acompanhar as etapas de Busca Ativa do aluno.
Future<void> mostrarFichaBuscaAtiva(
  BuildContext context, {
  required RiscoAluno risco,
  required void Function(StatusBuscaAtiva status, String detalhe, String responsavel) onSalvar,
}) {
  return mostrarModal(
    context,
    titulo: 'Busca Ativa Escolar',
    subtitulo: '${risco.aluno.nome} · ${risco.escola.nome}',
    conteudo: (ctx) => _ConteudoFichaBuscaAtiva(risco: risco, onSalvar: onSalvar),
  );
}

class _ConteudoFichaBuscaAtiva extends StatefulWidget {
  const _ConteudoFichaBuscaAtiva({required this.risco, required this.onSalvar});

  final RiscoAluno risco;
  final void Function(StatusBuscaAtiva, String, String) onSalvar;

  @override
  State<_ConteudoFichaBuscaAtiva> createState() => _ConteudoFichaBuscaAtivaState();
}

class _ConteudoFichaBuscaAtivaState extends State<_ConteudoFichaBuscaAtiva> {
  late StatusBuscaAtiva _statusSelecionado;
  final _detalheController = TextEditingController();
  final _responsavelController = TextEditingController(text: 'Equipe de Orientação Pedagógica');

  @override
  void initState() {
    super.initState();
    _statusSelecionado = widget.risco.statusBuscaAtiva;
  }

  @override
  void dispose() {
    _detalheController.dispose();
    _responsavelController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final r = widget.risco;

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Bloco com diagnóstico do risco
          Container(
            padding: const EdgeInsets.all(Espaco.m),
            decoration: BoxDecoration(
              color: r.nivel.cor.withValues(alpha: .08),
              borderRadius: BorderRadius.circular(Raio.m),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Etiqueta('Risco ${r.nivel.rotulo} (${r.pontuacao}/100)', cor: r.nivel.cor),
                    const SizedBox(width: Espaco.p),
                    Etiqueta('Frequência: ${Formato.porcento(r.aluno.frequencia)}', cor: corFrequencia(r.aluno.frequencia)),
                    if (r.faltasConsecutivas > 0) ...[
                      const SizedBox(width: Espaco.p),
                      Etiqueta('${r.faltasConsecutivas} faltas seguidas', cor: Cores.perigo),
                    ],
                  ],
                ),
                const SizedBox(height: Espaco.p),
                Text('Motivos diagnosticados:', style: t.bodySmall?.copyWith(fontWeight: FontWeight.w700)),
                const SizedBox(height: 2),
                for (final motivo in r.motivos)
                  Padding(
                    padding: const EdgeInsets.only(left: 4, top: 2),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('• ', style: TextStyle(color: Cores.textoFraco)),
                        Expanded(child: Text(motivo, style: t.bodySmall)),
                      ],
                    ),
                  ),
                const SizedBox(height: Espaco.p),
                Text(
                  'Responsável legal: ${r.aluno.responsavel} · Turma: ${r.turma.nome}',
                  style: t.bodySmall?.copyWith(color: Cores.textoFraco),
                ),
              ],
            ),
          ),
          const SizedBox(height: Espaco.g),

          // Formulário de registro de nova ação
          Text('Atualizar etapa da busca ativa', style: t.titleMedium),
          const SizedBox(height: Espaco.m),

          DropdownButtonFormField<StatusBuscaAtiva>(
            initialValue: _statusSelecionado,
            decoration: const InputDecoration(
              labelText: 'Etapa atual do acompanhamento',
              border: OutlineInputBorder(),
            ),
            items: [
              for (final st in StatusBuscaAtiva.values)
                DropdownMenuItem(
                  value: st,
                  child: Row(
                    children: [
                      Container(
                        width: 10,
                        height: 10,
                        decoration: BoxDecoration(color: st.cor, shape: BoxShape.circle),
                      ),
                      const SizedBox(width: Espaco.p),
                      Text(st.rotulo),
                    ],
                  ),
                ),
            ],
            onChanged: (v) {
              if (v != null) setState(() => _statusSelecionado = v);
            },
          ),
          const SizedBox(height: Espaco.m),

          TextField(
            controller: _responsavelController,
            decoration: const InputDecoration(
              labelText: 'Profissional ou órgão responsável',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: Espaco.m),

          TextField(
            controller: _detalheController,
            maxLines: 3,
            decoration: const InputDecoration(
              labelText: 'Relato da intervenção / contato / visita',
              hintText: 'Descreva a tentativa de contato, visita domiciliar ou encaminhamento feito...',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: Espaco.g),

          // Botões de ação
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
                  final detalhe = _detalheController.text.trim();
                  final resp = _responsavelController.text.trim();
                  widget.onSalvar(
                    _statusSelecionado,
                    detalhe.isEmpty ? 'Atualização de status para ${_statusSelecionado.rotulo}' : detalhe,
                    resp.isEmpty ? 'Equipe de Orientação Pedagógica' : resp,
                  );
                  Navigator.of(context).pop();
                },
                icon: const Icon(Icons.check_rounded, size: 18),
                label: const Text('Registrar ação'),
              ),
            ],
          ),

          // Histórico de intervenções
          if (r.historico.isNotEmpty) ...[
            const SizedBox(height: Espaco.g),
            const Divider(),
            const SizedBox(height: Espaco.m),
            Text('Histórico de intervenções', style: t.titleMedium),
            const SizedBox(height: Espaco.m),
            for (final h in r.historico.reversed)
              Padding(
                padding: const EdgeInsets.only(bottom: Espaco.m),
                child: Container(
                  padding: const EdgeInsets.all(Espaco.m),
                  decoration: BoxDecoration(
                    color: Cores.fundo,
                    borderRadius: BorderRadius.circular(Raio.m),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Etiqueta(h.status.rotulo, cor: h.status.cor),
                          Text(Formato.data(h.data), style: t.bodySmall?.copyWith(color: Cores.textoFraco)),
                        ],
                      ),
                      const SizedBox(height: Espaco.xs),
                      Text(h.detalhe, style: t.bodyMedium),
                      const SizedBox(height: 2),
                      Text('Registrado por: ${h.responsavel}', style: t.bodySmall?.copyWith(color: Cores.textoFraco)),
                    ],
                  ),
                ),
              ),
          ],
        ],
      ),
    );
  }
}
