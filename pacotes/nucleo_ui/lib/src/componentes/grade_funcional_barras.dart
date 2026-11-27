import 'package:flutter/material.dart';

import '../tema/tokens.dart';
import 'cartoes.dart';
import 'grade_funcional_modelos.dart';
import 'grade_funcional_motor.dart';
import 'textos.dart';

/// Barra de comandos superior da grade funcional (importação, cálculos, colunas, filtros e exportação).
class BarraFerramentasGrade extends StatelessWidget {
  const BarraFerramentasGrade({
    super.key,
    required this.filtrados,
    required this.total,
    required this.filtrosAtivos,
    required this.calculadasAtivas,
    required this.exibirFiltros,
    required this.temNumericas,
    required this.temImportacao,
    required this.temDados,
    required this.aoImportar,
    required this.aoAbrirCalculadora,
    required this.aoAbrirColunas,
    required this.aoAlternarFiltros,
    required this.aoExportar,
  });

  final int filtrados;
  final int total;
  final int filtrosAtivos;
  final int calculadasAtivas;
  final bool exibirFiltros;
  final bool temNumericas;
  final bool temImportacao;
  final bool temDados;
  final VoidCallback aoImportar;
  final VoidCallback aoAbrirCalculadora;
  final VoidCallback aoAbrirColunas;
  final VoidCallback aoAlternarFiltros;
  final VoidCallback aoExportar;

  @override
  Widget build(BuildContext context) {
    final cor = Theme.of(context).colorScheme.primary;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: Espaco.m, vertical: Espaco.m),
      decoration: const BoxDecoration(
        color: Cores.superficie,
        border: Border(bottom: BorderSide(color: Cores.borda)),
      ),
      child: Wrap(
        spacing: Espaco.p,
        runSpacing: Espaco.p,
        crossAxisAlignment: WrapCrossAlignment.center,
        alignment: WrapAlignment.spaceBetween,
        children: [
          Wrap(
            spacing: Espaco.p,
            runSpacing: Espaco.p,
            children: [
              Etiqueta('$filtrados de $total reg.', cor: cor, icone: Icons.table_rows_rounded),
              if (filtrosAtivos > 0)
                Etiqueta(Formato.plural(filtrosAtivos, 'filtro'), cor: Cores.info, icone: Icons.filter_alt_rounded),
              if (calculadasAtivas > 0)
                Etiqueta(Formato.plural(calculadasAtivas, 'cálculo'), cor: Cores.inclusao, icone: Icons.functions_rounded),
            ],
          ),
          Wrap(
            spacing: Espaco.p,
            runSpacing: Espaco.p,
            children: [
              if (temImportacao)
                FilledButton.tonalIcon(
                  onPressed: aoImportar,
                  icon: const Icon(Icons.upload_file_rounded, size: 17),
                  label: const Text('Importar CSV'),
                ),
              if (temNumericas)
                OutlinedButton.icon(
                  onPressed: aoAbrirCalculadora,
                  icon: const Icon(Icons.functions_rounded, size: 17),
                  label: const Text('Cálculos'),
                ),
              OutlinedButton.icon(
                onPressed: aoAbrirColunas,
                icon: const Icon(Icons.view_column_rounded, size: 17),
                label: const Text('Colunas'),
              ),
              OutlinedButton.icon(
                onPressed: aoAlternarFiltros,
                icon: Icon(
                  exibirFiltros ? Icons.filter_alt_off_rounded : Icons.filter_alt_outlined,
                  size: 17,
                ),
                label: Text(exibirFiltros ? 'Ocultar filtros' : 'Filtrar palavras'),
              ),
              OutlinedButton.icon(
                onPressed: temDados ? aoExportar : null,
                icon: const Icon(Icons.download_rounded, size: 17),
                label: const Text('Exportar'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Barra de chips removíveis para filtros ativos, ordenação e agrupamento.
class ChipsFiltrosGrade<T> extends StatelessWidget {
  const ChipsFiltrosGrade({
    super.key,
    required this.filtros,
    required this.mapa,
    required this.colunaOrdenacao,
    required this.direcao,
    required this.colunaAgrupamento,
    required this.aoRemoverFiltro,
    required this.aoLimparOrdenacao,
    required this.aoLimparAgrupamento,
    required this.aoLimparTudo,
  });

  final Map<String, String> filtros;
  final Map<String, ColunaGrade<T>> mapa;
  final String? colunaOrdenacao;
  final DirecaoOrdenacaoGrade direcao;
  final String? colunaAgrupamento;
  final void Function(String chave) aoRemoverFiltro;
  final VoidCallback aoLimparOrdenacao;
  final VoidCallback aoLimparAgrupamento;
  final VoidCallback aoLimparTudo;

  @override
  Widget build(BuildContext context) {
    final cor = Theme.of(context).colorScheme.primary;
    final ativos = filtros.entries.where((e) => e.value.trim().isNotEmpty).toList();
    if (ativos.isEmpty && colunaOrdenacao == null && colunaAgrupamento == null) {
      return const SizedBox.shrink();
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: Espaco.m, vertical: Espaco.p),
      color: Cores.fundo,
      child: Wrap(
        spacing: Espaco.p,
        runSpacing: Espaco.p,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          for (final f in ativos)
            InputChip(
              label: Text('${mapa[f.key]?.titulo ?? f.key}: "${f.value}"'),
              onDeleted: () => aoRemoverFiltro(f.key),
            ),
          if (colunaOrdenacao != null && direcao != DirecaoOrdenacaoGrade.nenhuma)
            InputChip(
              avatar: Icon(
                direcao == DirecaoOrdenacaoGrade.crescente
                    ? Icons.arrow_upward_rounded
                    : Icons.arrow_downward_rounded,
                size: 16,
                color: cor,
              ),
              label: Text('Ordem: ${mapa[colunaOrdenacao]?.titulo ?? colunaOrdenacao}'),
              onDeleted: aoLimparOrdenacao,
            ),
          if (colunaAgrupamento != null)
            InputChip(
              label: Text('Grupo: ${mapa[colunaAgrupamento]?.titulo ?? colunaAgrupamento}'),
              onDeleted: aoLimparAgrupamento,
            ),
          if (ativos.isNotEmpty)
            TextButton(onPressed: aoLimparTudo, child: const Text('Limpar filtros')),
        ],
      ),
    );
  }
}

/// Rodapé com agregações clicáveis por coluna (Soma, Média, Mediana, Mínimo, Máximo, Contagem).
class RodapeAgregacoesGrade<T> extends StatelessWidget {
  const RodapeAgregacoesGrade({
    super.key,
    required this.ordenados,
    required this.visiveis,
    required this.calculadas,
    required this.mapa,
    required this.agregacoes,
    required this.aoCiclarAgregacao,
  });

  final List<T> ordenados;
  final List<ColunaGrade<T>> visiveis;
  final List<ColunaCalculada<T>> calculadas;
  final Map<String, ColunaGrade<T>> mapa;
  final Map<String, TipoAgregacao> agregacoes;
  final void Function(String chave, TipoAgregacao tipoAtual) aoCiclarAgregacao;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final cor = Theme.of(context).colorScheme.primary;

    return Container(
      decoration: BoxDecoration(
        color: Color.lerp(Cores.superficie, cor, 0.05),
        border: const Border(top: BorderSide(color: Cores.borda)),
      ),
      child: Row(
        children: [
          SizedBox(width: 44, child: Center(child: Icon(Icons.functions_rounded, size: 16, color: cor))),
          for (var i = 0; i < visiveis.length; i++)
            _celulaColuna(t, visiveis[i], primeiroTexto: i == 0, cor: cor),
          for (final calc in calculadas) _celulaCalculada(t, calc, cor),
        ],
      ),
    );
  }

  Widget _celulaColuna(TextTheme t, ColunaGrade<T> col, {required bool primeiroTexto, required Color cor}) {
    final tipo = agregacoes[col.chave] ?? col.agregacaoEfetiva;
    final res = col.ehNumerica
        ? MotorGradeFuncional.calcularAgregacao([for (final item in ordenados) col.numero?.call(item)])
        : null;
    final valor = col.ehNumerica
        ? MotorGradeFuncional.formatarAgregacao(tipo, res, totalRegistros: ordenados.length, formatador: col.formatarNumero)
        : (primeiroTexto ? '${ordenados.length} reg.' : '');

    return InkWell(
      onTap: col.ehNumerica ? () => aoCiclarAgregacao(col.chave, tipo) : null,
      child: Container(
        width: col.largura,
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
        alignment: col.ehNumerica ? Alignment.centerRight : Alignment.centerLeft,
        child: valor.isEmpty
            ? const SizedBox.shrink()
            : Text(
                col.ehNumerica ? '${tipo.rotulo}: $valor' : valor,
                textAlign: col.ehNumerica ? TextAlign.right : TextAlign.left,
                style: t.bodySmall?.copyWith(fontWeight: FontWeight.w800, color: cor),
              ),
      ),
    );
  }

  Widget _celulaCalculada(TextTheme t, ColunaCalculada<T> calc, Color cor) {
    final tipo = agregacoes[calc.chave] ?? calc.agregacao;
    final res = MotorGradeFuncional.calcularAgregacao([for (final item in ordenados) calc.calcular(item, mapa)]);
    final valor = MotorGradeFuncional.formatarAgregacao(tipo, res, totalRegistros: ordenados.length, formatador: calc.formatar);

    return InkWell(
      onTap: () => aoCiclarAgregacao(calc.chave, tipo),
      child: Container(
        width: 140,
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
        alignment: Alignment.centerRight,
        child: Text(
          '${tipo.rotulo}: $valor',
          textAlign: TextAlign.right,
          style: t.bodySmall?.copyWith(fontWeight: FontWeight.w800, color: cor),
        ),
      ),
    );
  }
}

/// Barra inferior estilo planilha exibindo estatísticas completas da coluna ativa ou das linhas marcadas.
class BarraResumoGrade<T> extends StatelessWidget {
  const BarraResumoGrade({
    super.key,
    required this.baseResumo,
    required this.selecaoAtiva,
    required this.numericas,
    required this.colResumo,
    required this.aoSelecionarColuna,
  });

  final List<T> baseResumo;
  final bool selecaoAtiva;
  final List<ColunaGrade<T>> numericas;
  final ColunaGrade<T>? colResumo;
  final void Function(String chave) aoSelecionarColuna;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final cor = Theme.of(context).colorScheme.primary;
    final agg = colResumo == null
        ? null
        : MotorGradeFuncional.calcularAgregacao([for (final i in baseResumo) colResumo!.numero?.call(i)]);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: Espaco.m, vertical: Espaco.m),
      decoration: const BoxDecoration(
        color: Cores.fundo,
        border: Border(top: BorderSide(color: Cores.borda)),
      ),
      child: Wrap(
        spacing: Espaco.m,
        runSpacing: Espaco.p,
        crossAxisAlignment: WrapCrossAlignment.center,
        alignment: WrapAlignment.spaceBetween,
        children: [
          Wrap(
            spacing: Espaco.p,
            runSpacing: Espaco.p,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                selecaoAtiva
                    ? Formato.plural(baseResumo.length, 'selecionado')
                    : 'Agregações (${baseResumo.length} reg.)',
                style: t.bodySmall?.copyWith(fontWeight: FontWeight.w700, color: Cores.texto),
              ),
              if (numericas.length > 1)
                for (final c in numericas)
                  ChoiceChip(
                    selected: colResumo?.chave == c.chave,
                    label: Text(c.titulo),
                    onSelected: (_) => aoSelecionarColuna(c.chave),
                  ),
            ],
          ),
          if (agg != null && colResumo != null)
            Wrap(
              spacing: Espaco.p,
              runSpacing: Espaco.p,
              children: [
                _tag('Soma', colResumo!, TipoAgregacao.soma, agg, cor),
                _tag('Média', colResumo!, TipoAgregacao.media, agg, Cores.info),
                _tag('Mediana', colResumo!, TipoAgregacao.mediana, agg, Cores.inclusao),
                _tag('Mín', colResumo!, TipoAgregacao.minimo, agg, Cores.alerta),
                _tag('Máx', colResumo!, TipoAgregacao.maximo, agg, Cores.sucesso),
              ],
            ),
        ],
      ),
    );
  }

  Widget _tag(String rotulo, ColunaGrade<T> col, TipoAgregacao tipo, ResultadoAgregacao agg, Color cor) {
    final v = MotorGradeFuncional.formatarAgregacao(tipo, agg, formatador: col.formatarNumero);
    return Etiqueta('$rotulo: $v', cor: cor);
  }
}

/// Controle compacto de paginação da grade funcional.
class PaginacaoGrade extends StatelessWidget {
  const PaginacaoGrade({
    super.key,
    required this.atual,
    required this.total,
    required this.de,
    required this.ate,
    required this.registros,
    required this.aoMudar,
  });

  final int atual;
  final int total;
  final int de;
  final int ate;
  final int registros;
  final void Function(int novaPagina) aoMudar;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: Espaco.m, vertical: Espaco.p),
      decoration: const BoxDecoration(border: Border(top: BorderSide(color: Cores.borda))),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text('Mostrando $de–$ate de $registros', style: t.bodySmall),
          Row(
            children: [
              IconButton(onPressed: atual > 0 ? () => aoMudar(atual - 1) : null, icon: const Icon(Icons.chevron_left_rounded)),
              Text('${atual + 1} / $total', style: t.bodyMedium),
              IconButton(onPressed: atual < total - 1 ? () => aoMudar(atual + 1) : null, icon: const Icon(Icons.chevron_right_rounded)),
            ],
          ),
        ],
      ),
    );
  }
}
