import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nucleo/nucleo.dart';
import 'package:nucleo_ui/nucleo_ui.dart';

import '../dados/planos_clinicos_demo.dart';
import '../dominio/pei.dart';
import '../dominio/planos_clinicos.dart';

/// Modal em 3 modos para trazer PTI/PEI clínico ao portal (Integração Direta, OCR ou Manual).
Future<void> mostrarImportarPtiModal(
  BuildContext context,
  WidgetRef ref, {
  required String alunoId,
  required String alunoNome,
}) async {
  var modo = OrigemPlanoClinico.integracaoDireta;
  var area = AreaPei.comunicacao;
  var autorizado = true;
  final instCtrl = TextEditingController(text: 'Clínica Transcender · Quati Gestão');
  final profCtrl = TextEditingController(text: 'Dra. Bianca Rocha');
  final espCtrl = TextEditingController(text: 'Fonoaudiologia');
  final metaCtrl = TextEditingController(
    text: 'Solicitar apoio usando prancha visual ou frases curtas em sala',
  );
  final salaCtrl = TextEditingController(
    text: 'Deixar os cartões de comunicação na borda da carteira durante as tarefas.',
  );

  void aplicarModeloOcr() {
    instCtrl.text = 'UBS Centro Auriflama';
    profCtrl.text = 'Dr. Lucas Mendes';
    espCtrl.text = 'Terapia Ocupacional';
    metaCtrl.text = 'Sequenciar atividades em blocos de 10 minutos com pausa sensorial';
    salaCtrl.text = 'Usar checklist visual com 3 etapas e intervalo guiado.';
  }

  await mostrarCadastroEmPassos(
    context,
    titulo: 'Integrar PTI / PEI Clínico',
    subtitulo: 'Aluno(a): $alunoNome · Trava LGPD obrigatória da família',
    preenchimentoRapido: aplicarModeloOcr,
    passos: [
      PassoCadastro(
        titulo: 'Origem do PTI',
        construir: (ctx) => StatefulBuilder(
          builder: (ctx, setS) {
            final t = Theme.of(ctx).textTheme;
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Aviso(
                  titulo: 'Três formas de integração',
                  texto: 'Receba direto do Quati Gestão/Cinic, leia PDF/foto por OCR ou cadastre manualmente.',
                  cor: Cores.inclusao,
                  icone: Icons.health_and_safety_outlined,
                ),
                const SizedBox(height: Espaco.m),
                for (final o in OrigemPlanoClinico.values)
                  Padding(
                    padding: const EdgeInsets.only(bottom: Espaco.p),
                    child: Superficie(
                      padding: const EdgeInsets.all(Espaco.m),
                      onTap: () => setS(() {
                        modo = o;
                        if (o == OrigemPlanoClinico.ocrArquivo) aplicarModeloOcr();
                      }),
                      child: Row(
                        children: [
                          Icon(o.icone, color: modo == o ? o.cor : Cores.textoFraco),
                          const SizedBox(width: Espaco.m),
                          Expanded(child: Text(o.rotulo, style: t.bodyMedium?.copyWith(fontWeight: FontWeight.w700))),
                          if (modo == o) Icon(Icons.check_circle_rounded, color: o.cor),
                        ],
                      ),
                    ),
                  ),
                if (modo == OrigemPlanoClinico.ocrArquivo)
                  OutlinedButton.icon(
                    onPressed: () => setS(aplicarModeloOcr),
                    icon: const Icon(Icons.document_scanner_outlined, size: 18),
                    label: const Text('Simular leitura OCR de PDF/foto da UBS'),
                  ),
              ],
            );
          },
        ),
      ),
      PassoCadastro(
        titulo: 'Metas e LGPD',
        construir: (ctx) => StatefulBuilder(
          builder: (ctx, setS) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextField(controller: instCtrl, decoration: const InputDecoration(labelText: 'Clínica / UBS / Origem')),
              const SizedBox(height: Espaco.m),
              Row(
                children: [
                  Expanded(child: TextField(controller: profCtrl, decoration: const InputDecoration(labelText: 'Profissional'))),
                  const SizedBox(width: Espaco.m),
                  Expanded(child: TextField(controller: espCtrl, decoration: const InputDecoration(labelText: 'Especialidade'))),
                ],
              ),
              const SizedBox(height: Espaco.m),
              DropdownButtonFormField<AreaPei>(
                initialValue: area,
                decoration: const InputDecoration(labelText: 'Área do desenvolvimento'),
                items: [for (final a in AreaPei.values) DropdownMenuItem(value: a, child: Text(a.titulo))],
                onChanged: (v) => setS(() => area = v ?? area),
              ),
              const SizedBox(height: Espaco.m),
              TextField(controller: metaCtrl, decoration: const InputDecoration(labelText: 'Meta principal do PTI')),
              const SizedBox(height: Espaco.m),
              TextField(controller: salaCtrl, decoration: const InputDecoration(labelText: 'O que a escola pode fazer em sala')),
              const SizedBox(height: Espaco.m),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                value: autorizado,
                onChanged: (v) => setS(() => autorizado = v),
                title: const Text('Família autorizou no EducaIn Família (LGPD)'),
                subtitle: const Text('Sem autorização explícita o plano fica bloqueado para uso no PEI.'),
              ),
            ],
          ),
        ),
      ),
    ],
    aoConcluir: () async {
      final hoje = ref.read(hojeProvider);
      ref.read(planosClinicosProvider.notifier).receberPlano(
            PlanoClinicoRecebido(
              id: 'pti-${hoje.microsecondsSinceEpoch}',
              alunoId: alunoId,
              titulo: 'PTI · ${espCtrl.text.trim()}',
              instituicao: instCtrl.text.trim(),
              profissional: profCtrl.text.trim(),
              especialidade: espCtrl.text.trim(),
              origem: modo,
              arquivoOriginal: modo == OrigemPlanoClinico.ocrArquivo ? 'pti_lido_ocr.pdf' : null,
              emitidoEm: hoje,
              validade: hoje.add(const Duration(days: 150)),
              statusAutorizacao: autorizado
                  ? StatusAutorizacaoFamilia.autorizada
                  : StatusAutorizacaoFamilia.pendente,
              compartilharEvolucaoClinica: autorizado,
              metas: [
                MetaPti(
                  id: 'mp-${hoje.microsecondsSinceEpoch}',
                  area: area,
                  objetivo: metaCtrl.text.trim(),
                  orientacaoSala: salaCtrl.text.trim(),
                ),
              ],
            ),
          );
    },
  );
  instCtrl.dispose();
  profCtrl.dispose();
  espCtrl.dispose();
  metaCtrl.dispose();
  salaCtrl.dispose();
}
