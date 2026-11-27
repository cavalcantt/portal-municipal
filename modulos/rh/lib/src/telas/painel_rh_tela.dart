import 'package:cadastros/cadastros.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:nucleo_ui/nucleo_ui.dart';

import '../dados/providers.dart';
import '../dominio/pessoas.dart';
import '../widgets/apoio_rh.dart';

/// Painel de pessoas: quem está de plantão agora, o que vence e o custo da folha.
class PainelRhTela extends ConsumerWidget {
  const PainelRhTela({super.key});

  static const passos = [
    PassoAjuda(titulo: 'Painel de pessoas', texto: 'Quem está de plantão agora, os buracos da escala, o que vence (férias, exames, CNH) e o custo da folha do mês.'),
    PassoAjuda(alvo: 'plantao', titulo: 'Plantão agora', texto: 'A equipe do turno atual. Cada turno precisa de agente funerário, motorista e atendente.'),
    PassoAjuda(alvo: 'vence', titulo: 'Vence logo', texto: 'Férias que vencem viram pagamento em dobro. ASO vencido e CNH vencida impedem a pessoa de trabalhar.'),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pessoas = ref.watch(colaboradoresProvider);
    final escala = ref.watch(escalaProvider);
    final venc = ref.watch(vencimentosProvider);
    final holerites = ref.watch(holeritesProvider);
    final cad = ref.watch(cadastrosProvider);
    final agora = DateTime.now();
    final turno = agora.hour >= 7 && agora.hour < 19 ? Turno.dia : Turno.noite;
    final diaTurno = turno == Turno.noite && agora.hour < 7 ? DateTime(agora.year, agora.month, agora.day - 1) : DateTime(agora.year, agora.month, agora.day);
    final noTurno = [for (final m in escala[(diaTurno, turno)] ?? const <String>[]) ?pessoas.where((p) => p.matricula == m).firstOrNull];
    final buracos = buracosNaEscala(escala, pessoas);
    final custo = holerites.fold(0.0, (s, h) => s + h.custoEmpresa);
    final extras = pessoas.fold(0.0, (s, p) => s + p.horasExtrasMes);

    return TelaPadrao(
      titulo: 'Painel de pessoas',
      subtitulo: '${Formato.plural(pessoas.length, 'colaborador', 'colaboradores')} · plantão 24h em 4 equipes',
      passos: passos,
      filhos: [
        if (buracos.isNotEmpty)
          DicaSistema(
            texto: '${Formato.plural(buracos.length, 'turno', 'turnos')} nos próximos 7 dias sem ${buracos.first.falta.rotulo.toLowerCase()}. O primeiro é ${Formato.diaMes(buracos.first.dia)}, ${buracos.first.turno.rotulo.toLowerCase()}.',
            acao: 'Ver escala',
            aoAgir: () => context.go('/rh/escalas'),
          ),
        Grade(
          maxColunas: 4,
          larguraMinima: 210,
          filhos: [
            CartaoIndicador(rotulo: 'Colaboradores', valor: Formato.inteiro(pessoas.length), icone: Icons.groups_2_outlined, detalhe: '${pessoas.where((p) => p.jornada == Jornada.plantao12x36).length} no plantão 12x36'),
            CartaoIndicador(rotulo: 'Custo da folha', valor: Formato.moedaCurta(custo), icone: Icons.payments_outlined, detalhe: 'Com FGTS e provisões', onTap: () => context.go('/rh/folha')),
            CartaoIndicador(
              rotulo: 'Vence em 60 dias',
              valor: Formato.inteiro(venc.length),
              icone: Icons.event_busy_outlined,
              cor: venc.any((v) => v.dias < 0) ? Cores.perigo : Cores.alerta,
              detalhe: '${venc.where((v) => v.dias < 0).length} já vencido',
              onTap: () => context.go('/rh/vencimentos'),
            ),
            CartaoIndicador(rotulo: 'Horas extras no mês', valor: '${Formato.inteiro(extras)}h', icone: Icons.more_time_rounded, detalhe: 'Banco de horas: ${Formato.inteiro(pessoas.fold(0.0, (s, p) => s + p.bancoHoras))}h'),
          ],
        ),
        ColunasResponsivas(
          filhos: [
            AlvoAjuda(
              id: 'plantao',
              child: Secao(
                titulo: 'De plantão agora',
                subtitulo: '${turno.rotulo} · ${Formato.diaMes(diaTurno)}',
                child: Column(
                  children: [
                    for (final f in FuncaoPlantao.values) ...[
                      Builder(
                        builder: (context) {
                          final p = noTurno.where((x) => x.plantao == f).firstOrNull;
                          return CartaoItem(
                            inicio: p == null ? const Icon(Icons.person_off_outlined, color: Cores.perigo) : AvatarPessoa(p),
                            titulo: p?.nome ?? 'Ninguém escalado',
                            subtitulo: f.rotulo,
                            alerta: p == null ? (texto: 'Sem ${f.rotulo.toLowerCase()}', cor: Cores.perigo) : null,
                            explicacaoAlerta: 'Escale alguém na tela de escalas.',
                          );
                        },
                      ),
                      const SizedBox(height: Espaco.m),
                    ],
                  ],
                ),
              ),
            ),
            AlvoAjuda(
              id: 'vence',
              child: Secao(
                titulo: 'Vence logo',
                subtitulo: 'Férias, exames, CNH e vacinas',
                acao: TextButton(onPressed: () => context.go('/rh/vencimentos'), child: const Text('Ver todos')),
                child: ListaCartoes<Vencimento>(
                  itens: venc.take(5).toList(),
                  cartao: (v) => CartaoItem(
                    inicio: AvatarPessoa(v.pessoa),
                    titulo: '${v.tipo.rotulo} · ${v.pessoa.nome}',
                    subtitulo: '${v.texto} · ${cad.setor(v.pessoa.setor)?.nome ?? v.pessoa.setor}',
                    alerta: (texto: v.dias < 0 ? 'Vencido' : 'Em ${v.dias} dias', cor: v.dias < 0 ? Cores.perigo : Cores.alerta),
                    explicacaoAlerta: v.texto,
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
