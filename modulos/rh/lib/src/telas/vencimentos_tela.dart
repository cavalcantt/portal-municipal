import 'package:cadastros/cadastros.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nucleo_ui/nucleo_ui.dart';

import '../dados/providers.dart';
import '../dominio/pessoas.dart';
import '../widgets/apoio_rh.dart';

/// Férias, exames e documentos que vencem. Numa funerária pesa mais: o
/// preparo de corpos exige ASO em dia e vacina, e o motorista precisa da CNH.
class VencimentosTela extends ConsumerStatefulWidget {
  const VencimentosTela({super.key});

  static const passos = [
    PassoAjuda(titulo: 'Férias e documentos', texto: 'Tudo o que vence nos próximos 60 dias, do mais urgente para o menos.'),
    PassoAjuda(alvo: 'lista', titulo: 'Por que importa', texto: 'Férias fora do prazo são pagas em dobro. ASO vencido e falta de vacina expõem a empresa na fiscalização (NR-7 e NR-32). CNH vencida tira o motorista da escala.'),
  ];

  @override
  ConsumerState<VencimentosTela> createState() => _VencimentosTelaState();
}

class _VencimentosTelaState extends ConsumerState<VencimentosTela> {
  int _tipo = 0;

  @override
  Widget build(BuildContext context) {
    final todos = ref.watch(vencimentosProvider);
    final cad = ref.watch(cadastrosProvider);
    const tipos = [null, TipoVencimento.ferias, TipoVencimento.aso, TipoVencimento.cnh];
    final lista = [for (final v in todos) if (tipos[_tipo] == null || v.tipo == tipos[_tipo] || (_tipo == 2 && v.tipo == TipoVencimento.vacina)) v];
    return TelaPadrao(
      titulo: 'Férias e documentos',
      subtitulo: 'O que vence nos próximos 60 dias',
      passos: VencimentosTela.passos,
      filhos: [
        Grade(
          maxColunas: 4,
          larguraMinima: 200,
          filhos: [
            for (final t in TipoVencimento.values)
              CartaoIndicador(
                rotulo: t.rotulo,
                valor: Formato.inteiro(todos.where((v) => v.tipo == t).length),
                icone: switch (t) {
                  TipoVencimento.ferias => Icons.beach_access_outlined,
                  TipoVencimento.aso => Icons.medical_information_outlined,
                  TipoVencimento.cnh => Icons.badge_outlined,
                  TipoVencimento.vacina => Icons.vaccines_outlined,
                },
                cor: todos.any((v) => v.tipo == t && v.dias < 0) ? Cores.perigo : null,
                detalhe: '${todos.where((v) => v.tipo == t && v.dias < 0).length} vencido',
              ),
          ],
        ),
        BarraFiltros(
          dica: 'Buscar pessoa',
          aoBuscar: (_) {},
          rapidos: const [FiltroRapido('Todos'), FiltroRapido('Férias'), FiltroRapido('Saúde (ASO e vacina)'), FiltroRapido('CNH')],
          rapidoAtual: _tipo,
          aoMudarRapido: (v) => setState(() => _tipo = v),
        ),
        AlvoAjuda(
          id: 'lista',
          child: ListaCartoes<Vencimento>(
            itens: lista,
            vazio: const EstadoVazio(titulo: 'Nada vencendo', texto: 'Nenhum vencimento nos próximos 60 dias.', icone: Icons.verified_outlined),
            cartao: (v) => CartaoItem(
              inicio: AvatarPessoa(v.pessoa),
              titulo: '${v.pessoa.nome} · ${v.tipo.rotulo}',
              subtitulo: '${v.texto} · ${v.pessoa.funcao} · ${cad.setor(v.pessoa.setor)?.nome ?? v.pessoa.setor}',
              alerta: (texto: v.dias < 0 ? (v.data == null ? 'Pendente' : 'Vencido') : 'Em ${v.dias} dias', cor: v.dias < 0 ? Cores.perigo : (v.dias <= 30 ? Cores.alerta : Cores.info)),
              explicacaoAlerta: v.texto,
              direita: v.data == null ? null : Text(Formato.data(v.data!), style: Theme.of(context).textTheme.titleMedium),
            ),
          ),
        ),
      ],
    );
  }
}
