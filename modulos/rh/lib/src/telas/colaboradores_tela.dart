import 'package:cadastros/cadastros.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nucleo/nucleo.dart';
import 'package:nucleo_ui/nucleo_ui.dart';

import '../dados/providers.dart';
import '../dominio/folha.dart';
import '../dominio/pessoas.dart';
import '../widgets/apoio_rh.dart';

/// Colaboradores: a ficha de cada pessoa, com função, setor, jornada e o que
/// a lei exige para a função (insalubridade, CNH, exames).
class ColaboradoresTela extends ConsumerStatefulWidget {
  const ColaboradoresTela({super.key});

  static const passos = [
    PassoAjuda(titulo: 'Colaboradores', texto: 'A ficha de cada pessoa: função, setor, jornada, tempo de casa e banco de horas.'),
    PassoAjuda(alvo: 'lista', titulo: 'Ficha', texto: 'Toque para ver a prévia do holerite e os documentos. O salário só aparece para a diretoria e o RH.'),
  ];

  @override
  ConsumerState<ColaboradoresTela> createState() => _ColaboradoresTelaState();
}

class _ColaboradoresTelaState extends ConsumerState<ColaboradoresTela> {
  String _busca = '';
  Map<String, Set<String>> _sel = const {};

  @override
  Widget build(BuildContext context) {
    final pessoas = ref.watch(colaboradoresProvider);
    final cad = ref.watch(cadastrosProvider);
    final hoje = ref.watch(hojeProvider);
    final u = ref.watch(usuarioProvider);
    final veSalario = u?.cargo == Cargo.diretoria || u?.cargo == Cargo.analistaRh || u?.cargo == Cargo.administrador;
    final q = RegrasCadastro.normalizar(_busca.trim());
    final setores = _sel['Setor'] ?? const {};
    final jornadas = _sel['Jornada'] ?? const {};
    final lista = [
      for (final p in pessoas)
        if ((q.isEmpty || RegrasCadastro.normalizar('${p.matricula} ${p.nome} ${p.funcao}').contains(q)) &&
            (setores.isEmpty || setores.contains(cad.setor(p.setor)?.nome)) &&
            (jornadas.isEmpty || jornadas.contains(p.jornada.rotulo)))
          p,
    ];

    return TelaPadrao(
      titulo: 'Colaboradores',
      subtitulo: Formato.plural(pessoas.length, 'pessoa', 'pessoas'),
      passos: ColaboradoresTela.passos,
      filhos: [
        BarraFiltros(
          dica: 'Buscar nome, matrícula ou função',
          aoBuscar: (v) => setState(() => _busca = v),
          grupos: [
            GrupoFiltro('Setor', [for (final s in cad.setores) s.nome]),
            GrupoFiltro('Jornada', [for (final j in Jornada.values) j.rotulo]),
          ],
          selecionados: _sel,
          aoMudarSelecionados: (v) => setState(() => _sel = v),
        ),
        AlvoAjuda(
          id: 'lista',
          child: VisaoDados<Colaborador>(
            titulo: 'Equipe',
            itens: lista,
            chaveItem: (p) => p.matricula,
            rotuloContagem: 'pessoas',
            aoTocarItem: (p) => _ficha(context, p, veSalario),
            colunas: [
              ColunaGrade(chave: 'mat', titulo: 'Matrícula', texto: (p) => p.matricula, largura: 100),
              ColunaGrade(chave: 'nome', titulo: 'Nome', texto: (p) => p.nome, largura: 240),
              ColunaGrade(chave: 'funcao', titulo: 'Função', texto: (p) => p.funcao, largura: 200, agrupavel: true),
              ColunaGrade(chave: 'setor', titulo: 'Setor', texto: (p) => cad.setor(p.setor)?.nome ?? p.setor, largura: 200, agrupavel: true),
              ColunaGrade(chave: 'jornada', titulo: 'Jornada', texto: (p) => p.jornada.rotulo, largura: 140, agrupavel: true),
              ColunaGrade(chave: 'admissao', titulo: 'Admissão', texto: (p) => Formato.data(p.admissao), ordenavel: (p) => p.admissao.millisecondsSinceEpoch, largura: 110),
              ColunaGrade(chave: 'banco', titulo: 'Banco de horas', texto: (_) => '', numero: (p) => p.bancoHoras, largura: 120),
              if (veSalario) ColunaGrade(chave: 'salario', titulo: 'Salário', texto: (_) => '', numero: (p) => p.salario, formatarNumero: (v) => Formato.moeda(v), largura: 120),
            ],
            construtorCartoes: (context, itens) => ListaCartoes<Colaborador>(
              itens: itens,
              cartao: (p) => CartaoItem(
                inicio: AvatarPessoa(p),
                titulo: p.nome,
                subtitulo: '${p.matricula} · ${p.funcao} · ${cad.setor(p.setor)?.nome ?? p.setor} · ${p.jornada.rotulo} · ${tempoDeCasa(p.admissao, hoje)} de casa',
                etiquetas: [
                  if (p.plantao != null) Etiqueta(p.plantao!.rotulo, cor: Cores.info),
                  if (p.insalubridade) const Etiqueta('Insalubridade', cor: Cores.alerta),
                ],
                direita: veSalario ? Text(Formato.moeda(p.salario, casas: 0), style: Theme.of(context).textTheme.titleMedium) : null,
                onTap: () => _ficha(context, p, veSalario),
              ),
            ),
          ),
        ),
      ],
    );
  }

  void _ficha(BuildContext context, Colaborador p, bool veSalario) {
    final h = calcularHolerite(p);
    final hoje = ref.read(hojeProvider);
    mostrarModal<void>(
      context,
      titulo: p.nome,
      subtitulo: '${p.matricula} · ${p.funcao} · admitido em ${Formato.data(p.admissao)}',
      conteudo: (ctx) {
        final t = Theme.of(ctx).textTheme;
        Widget linha(String a, String b) => Padding(
          padding: const EdgeInsets.only(bottom: 6),
          child: Row(children: [Expanded(child: Text(a, style: t.bodyMedium)), Text(b, style: t.bodyMedium?.copyWith(fontWeight: FontWeight.w600))]),
        );
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Wrap(
              spacing: Espaco.p,
              runSpacing: Espaco.p,
              children: [
                Etiqueta(p.jornada.rotulo),
                if (p.plantao != null) Etiqueta('Plantão: ${p.plantao!.rotulo}', cor: Cores.info),
                if (p.insalubridade) const Etiqueta('Insalubridade grau máximo', cor: Cores.alerta),
                Etiqueta('Férias até ${Formato.data(p.limiteFerias(hoje))}', cor: Cores.textoSuave),
                if (p.asoValidade != null) Etiqueta('ASO até ${Formato.data(p.asoValidade!)}', cor: p.asoValidade!.isBefore(hoje) ? Cores.perigo : Cores.textoSuave),
                if (p.cnhValidade != null) Etiqueta('CNH até ${Formato.data(p.cnhValidade!)}', cor: Cores.textoSuave),
              ],
            ),
            const SizedBox(height: Espaco.g),
            Text('Ponto do mês', style: t.titleMedium),
            const SizedBox(height: Espaco.p),
            linha('Horas extras', '${Formato.inteiro(p.horasExtrasMes)}h'),
            linha('Horas noturnas', '${Formato.inteiro(p.horasNoturnasMes)}h'),
            linha('Faltas', Formato.inteiro(p.faltasMes)),
            linha('Banco de horas', '${Formato.inteiro(p.bancoHoras)}h'),
            if (veSalario) ...[
              const SizedBox(height: Espaco.g),
              Text('Prévia do holerite', style: t.titleMedium),
              const SizedBox(height: Espaco.p),
              for (final v in h.proventos) linha(v.nome, Formato.moeda(v.valor)),
              for (final v in h.descontos) linha(v.nome, '- ${Formato.moeda(v.valor)}'),
              const Divider(),
              linha('Líquido', Formato.moeda(h.liquido)),
              linha('Custo para a empresa (com FGTS e provisões)', Formato.moeda(h.custoEmpresa)),
            ],
          ],
        );
      },
      acoes: (ctx) => [FilledButton(onPressed: () => Navigator.pop(ctx), child: const Text('Fechar'))],
    );
  }
}
