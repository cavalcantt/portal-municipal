import 'package:cadastros/cadastros.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nucleo_ui/nucleo_ui.dart';

import '../dados/providers.dart';
import '../dominio/folha.dart';
import '../widgets/apoio_rh.dart';

/// Prévia da folha do mês: bruto, descontos, líquido e custo para a empresa,
/// por pessoa e por setor. A folha oficial sai da contabilidade.
class FolhaTela extends ConsumerWidget {
  const FolhaTela({super.key});

  static const passos = [
    PassoAjuda(titulo: 'Prévia da folha', texto: 'A conta do mês antes de fechar: salário, insalubridade, horas extras, adicional noturno, INSS e IR.'),
    PassoAjuda(alvo: 'setores', titulo: 'Custo por setor', texto: 'Quanto cada setor custa com FGTS e as provisões de 13º e férias. O INSS da empresa não entra porque depende do regime tributário.'),
    PassoAjuda(alvo: 'lista', titulo: 'É uma prévia', texto: 'As tabelas de INSS e IR estão no sistema e precisam ser conferidas todo ano. A folha oficial (eSocial e guias) continua com a contabilidade.'),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final hs = ref.watch(holeritesProvider);
    final cad = ref.watch(cadastrosProvider);
    final bruto = hs.fold(0.0, (s, h) => s + h.bruto);
    final liquido = hs.fold(0.0, (s, h) => s + h.liquido);
    final custo = hs.fold(0.0, (s, h) => s + h.custoEmpresa);
    final fgts = hs.fold(0.0, (s, h) => s + h.fgts);
    final porSetor = <String, double>{};
    for (final h in hs) {
      porSetor[h.pessoa.setor] = (porSetor[h.pessoa.setor] ?? 0) + h.custoEmpresa;
    }
    final setores = porSetor.entries.toList()..sort((a, b) => b.value.compareTo(a.value));
    final maior = setores.isEmpty ? 1.0 : setores.first.value;

    return TelaPadrao(
      titulo: 'Prévia da folha',
      subtitulo: 'Custo do mês por pessoa e por setor',
      passos: passos,
      filhos: [
        const DicaSistema(texto: 'Prévia gerencial. Confira as tabelas de INSS, IR e o salário mínimo a cada ano; a folha oficial sai da contabilidade.'),
        Grade(
          maxColunas: 4,
          larguraMinima: 200,
          filhos: [
            CartaoIndicador(rotulo: 'Bruto', valor: Formato.moedaCurta(bruto), icone: Icons.payments_outlined),
            CartaoIndicador(rotulo: 'Líquido a pagar', valor: Formato.moedaCurta(liquido), icone: Icons.account_balance_wallet_outlined),
            CartaoIndicador(rotulo: 'FGTS', valor: Formato.moedaCurta(fgts), icone: Icons.savings_outlined, detalhe: '8% do bruto'),
            CartaoIndicador(rotulo: 'Custo para a empresa', valor: Formato.moedaCurta(custo), icone: Icons.business_outlined, detalhe: 'Com FGTS, 13º e férias'),
          ],
        ),
        AlvoAjuda(
          id: 'setores',
          child: Secao(
            titulo: 'Custo por setor',
            child: BarrasHorizontais(
              larguraRotulo: 210,
              itens: [for (final e in setores) ItemGrafico(cad.setor(e.key)?.nome ?? e.key, e.value / maior, texto: Formato.moedaCurta(e.value))],
            ),
          ),
        ),
        AlvoAjuda(
          id: 'lista',
          child: VisaoDados<Holerite>(
            titulo: 'Holerites',
            itens: hs,
            chaveItem: (h) => h.pessoa.matricula,
            rotuloContagem: 'pessoas',
            colunas: [
              ColunaGrade(chave: 'nome', titulo: 'Nome', texto: (h) => h.pessoa.nome, largura: 240),
              ColunaGrade(chave: 'setor', titulo: 'Setor', texto: (h) => cad.setor(h.pessoa.setor)?.nome ?? h.pessoa.setor, largura: 200, agrupavel: true),
              ColunaGrade(chave: 'bruto', titulo: 'Bruto', texto: (_) => '', numero: (h) => h.bruto, formatarNumero: (v) => Formato.moeda(v), largura: 120),
              ColunaGrade(chave: 'desc', titulo: 'Descontos', texto: (_) => '', numero: (h) => h.totalDescontos, formatarNumero: (v) => Formato.moeda(v), largura: 120),
              ColunaGrade(chave: 'liq', titulo: 'Líquido', texto: (_) => '', numero: (h) => h.liquido, formatarNumero: (v) => Formato.moeda(v), largura: 120),
              ColunaGrade(chave: 'custo', titulo: 'Custo empresa', texto: (_) => '', numero: (h) => h.custoEmpresa, formatarNumero: (v) => Formato.moeda(v), largura: 130),
            ],
            construtorCartoes: (context, itens) => ListaCartoes<Holerite>(
              itens: itens,
              cartao: (h) => CartaoItem(
                inicio: AvatarPessoa(h.pessoa),
                titulo: h.pessoa.nome,
                subtitulo: [
                  for (final v in h.proventos.skip(1)) '${v.nome} ${Formato.moeda(v.valor, casas: 0)}',
                  for (final v in h.descontos) '${v.nome} -${Formato.moeda(v.valor, casas: 0)}',
                ].join(' · '),
                direita: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(Formato.moeda(h.liquido), style: Theme.of(context).textTheme.titleMedium),
                    Text('bruto ${Formato.moeda(h.bruto, casas: 0)}', style: Theme.of(context).textTheme.bodySmall),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
