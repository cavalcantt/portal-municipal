import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nucleo/nucleo.dart';
import 'package:nucleo_ui/nucleo_ui.dart';

import '../dados/providers.dart';
import '../dominio/pessoas.dart';

/// Escala de plantão 24h dos próximos 7 dias. Cada turno precisa de agente
/// funerário, motorista e atendente; o que falta aparece marcado.
class EscalasTela extends ConsumerWidget {
  const EscalasTela({super.key});

  static const passos = [
    PassoAjuda(titulo: 'Escala de plantão', texto: 'Os próximos 7 dias, de dia e de noite. A funerária atende 24h: todo turno precisa de agente funerário, motorista e atendente.'),
    PassoAjuda(alvo: 'grade', titulo: 'Buracos', texto: 'O turno com função faltando aparece com o aviso "Falta motorista". Toque em "Cobrir" para escalar alguém.'),
    PassoAjuda(alvo: 'grade', titulo: 'Regra do 12x36', texto: 'Quem trabalhou 12 horas descansa 36. O sistema não deixa escalar quem acabou de sair do turno anterior.'),
  ];

  static const _semana = ['seg', 'ter', 'qua', 'qui', 'sex', 'sáb', 'dom'];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final escala = ref.watch(escalaProvider);
    final pessoas = ref.watch(colaboradoresProvider);
    final hoje = ref.watch(hojeProvider);
    final buracos = buracosNaEscala(escala, pessoas);
    final dias = [for (var i = 0; i < 7; i++) DateTime(hoje.year, hoje.month, hoje.day + i)];
    final t = Theme.of(context).textTheme;
    Colaborador? p(String m) => pessoas.where((x) => x.matricula == m).firstOrNull;

    return TelaPadrao(
      titulo: 'Escala de plantão',
      subtitulo: '12x36 em 4 equipes · ${Formato.plural(buracos.length, 'buraco')} nos próximos 7 dias',
      passos: passos,
      filhos: [
        if (buracos.isEmpty) const DicaSistema(texto: 'Todos os turnos têm agente, motorista e atendente.'),
        AlvoAjuda(
          id: 'grade',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final d in dias)
                Padding(
                  padding: const EdgeInsets.only(bottom: Espaco.m),
                  child: Superficie(
                    padding: const EdgeInsets.all(Espaco.g),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(
                          width: 84,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(_semana[d.weekday - 1], style: t.bodySmall),
                              Text(Formato.diaMes(d), style: t.titleMedium),
                            ],
                          ),
                        ),
                        for (final turno in Turno.values)
                          Expanded(
                            child: Padding(
                              padding: const EdgeInsets.only(right: Espaco.m),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Icon(turno == Turno.dia ? Icons.wb_sunny_outlined : Icons.nightlight_outlined, size: 16, color: Cores.textoSuave),
                                      const SizedBox(width: 6),
                                      Expanded(child: Text(turno.rotulo, style: t.bodySmall?.copyWith(fontWeight: FontWeight.w700))),
                                    ],
                                  ),
                                  const SizedBox(height: Espaco.p),
                                  Wrap(
                                    spacing: Espaco.p,
                                    runSpacing: Espaco.p,
                                    children: [
                                      for (final m in escala[(d, turno)] ?? const <String>[])
                                        if (p(m) != null) Etiqueta('${p(m)!.primeiroNome} · ${p(m)!.plantao?.rotulo ?? p(m)!.funcao}', cor: Cores.info),
                                      for (final b in buracos.where((b) => b.dia == d && b.turno == turno)) ...[
                                        EtiquetaAlerta('Falta ${b.falta.rotulo.toLowerCase()}', cor: Cores.perigo, explicacao: 'Ninguém com a função ${b.falta.rotulo.toLowerCase()} neste turno.'),
                                        TextButton(onPressed: () => _cobrir(context, ref, d, turno, b.falta), child: const Text('Cobrir')),
                                      ],
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }

  void _cobrir(BuildContext context, WidgetRef ref, DateTime dia, Turno turno, FuncaoPlantao funcao) {
    final candidatos = ref.read(colaboradoresProvider).where((p) => p.plantao == funcao || (funcao == FuncaoPlantao.motorista && p.cnhValidade != null)).toList();
    mostrarModal<void>(
      context,
      titulo: 'Cobrir ${funcao.rotulo.toLowerCase()}',
      subtitulo: '${Formato.diaMes(dia)} · ${turno.rotulo}',
      conteudo: (ctx) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const DicaSistema(texto: 'Quem cobre um turno fora da escala recebe hora extra. Quem saiu do turno anterior não pode emendar.'),
          const SizedBox(height: Espaco.g),
          for (final c in candidatos)
            Padding(
              padding: const EdgeInsets.only(bottom: Espaco.p),
              child: OpcaoLista(
                titulo: c.nome,
                subtitulo: '${c.funcao} · banco de horas ${Formato.inteiro(c.bancoHoras)}h',
                onTap: () {
                  try {
                    ref.read(escalaProvider.notifier).escalar(dia, turno, c.matricula);
                    Navigator.pop(ctx);
                    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('${c.nome} escalado.')));
                  } on StateError catch (e) {
                    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message)));
                  }
                },
              ),
            ),
        ],
      ),
    );
  }
}
