import 'package:cadastros/cadastros.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nucleo_ui/nucleo_ui.dart';

import '../dados/providers.dart';
import '../dominio/enderecos.dart';
import '../dominio/leitura.dart';
import 'cadastro_material.dart';
import 'o_que_tem_aqui.dart';

/// No celular o resultado da leitura aparece em cartão por cima da câmera,
/// nunca numa lista que rola: leu, resolve ali e volta a ler.
Future<void> mostrarResultadoLeitura(BuildContext context, WidgetRef ref, {ResultadoCodigo? codigo, ProdutoLido? lido, String? erro}) async {
  if (lido != null) return _produtoLido(context, ref, lido);
  if (codigo is EnderecoEncontrado) return _endereco(context, ref, codigo);
  if (erro != null) return _naoAchou(context, ref, erro, codigo);
  if (codigo is CodigoDesconhecido) {
    return _naoAchou(context, ref, '"${codigo.bruto}" não é um item, uma etiqueta do sistema nem um código de barras válido.', null);
  }
}

/// Produto novo lido pelo rótulo ou pelo código: confere e cadastra.
Future<void> _produtoLido(BuildContext context, WidgetRef ref, ProdutoLido p) async {
  final cad = ref.read(cadastrosProvider);
  final linhas = <(String, String)>[
    if (p.marca != null && p.marca!.isNotEmpty) ('Marca', p.marca!),
    if (p.conteudo != null && p.conteudo!.isNotEmpty) ('Conteúdo', p.conteudo!),
    if (p.gtin != null && p.gtin!.isNotEmpty) ('Código de barras', p.gtin!),
    if (p.categoria != null) ('Categoria', cad.categoria(p.categoria!)?.nome ?? 'Escolher no cadastro'),
    if (p.lote != null && p.lote!.isNotEmpty) ('Lote', p.lote!),
    if (p.validade != null) ('Validade', Formato.data(p.validade!)),
  ];
  final abrir = await mostrarCartaoAcao<bool>(
    context,
    construir: (ctx) => ConteudoCartaoAcao(
      ilustracao: const Caixa3D(forma: FormaCaixa3D.pilha, tamanho: 72),
      titulo: p.descricaoCompleta,
      texto: 'Lido por: ${p.fonte}. Nada é salvo sozinho.',
      miolo: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (rotulo, valor) in linhas) _Linha(rotulo: rotulo, valor: valor),
          if (p.confianca == 'baixa' || p.observacao != null) ...[
            const SizedBox(height: Espaco.p),
            Aviso(titulo: 'Confira com atenção', texto: p.observacao ?? 'A leitura teve pouca certeza.', icone: Icons.visibility_outlined),
          ],
        ],
      ),
      principal: 'Conferir e cadastrar',
      aoPrincipal: () => Navigator.pop(ctx, true),
      secundario: 'Ler outro',
    ),
  );
  if (abrir == true && context.mounted) await abrirCadastroMaterial(context, ref, lido: p);
}

/// Linha "rótulo · valor" do que foi lido.
class _Linha extends StatelessWidget {
  const _Linha({required this.rotulo, required this.valor});
  final String rotulo;
  final String valor;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: Espaco.xs),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(width: 110, child: Text(rotulo, style: t.bodySmall)),
          Expanded(child: Text(valor, style: t.bodyMedium)),
        ],
      ),
    );
  }
}

/// QR de prateleira: diz o que está guardado ali.
Future<void> _endereco(BuildContext context, WidgetRef ref, EnderecoEncontrado r) async {
  final cad = ref.read(cadastrosProvider);
  final aqui = ref.read(enderecosProvider).itemEm(r.local, r.endereco);
  final item = aqui == null ? null : cad.item(aqui);
  // a etiqueta da prateleira responde "o que tem aqui": abre a posição com
  // saldo, lote e os lançamentos, em vez de só dizer o nome do material
  final ver = await mostrarCartaoAcao<bool>(
    context,
    construir: (ctx) => ConteudoCartaoAcao(
      ilustracao: const Caixa3D(forma: FormaCaixa3D.palete, tamanho: 72),
      titulo: '${cad.local(r.local)?.nome ?? r.local} · prateleira ${r.endereco}',
      texto: item == null ? 'Posição livre. Veja o que tem no restante do local.' : 'Guarda ${item.rotulo}.',
      principal: item == null ? 'Ver o local todo' : 'Ver o que tem aqui',
      aoPrincipal: () => Navigator.pop(ctx, true),
      secundario: 'Ler outro',
    ),
  );
  if (ver == true && context.mounted) await abrirOQueTemAqui(context, ref, local: r.local, endereco: item == null ? null : r.endereco);
}

/// Não achou: explica e oferece o caminho do cadastro.
Future<void> _naoAchou(BuildContext context, WidgetRef ref, String texto, ResultadoCodigo? codigo) async {
  final novo = codigo is ProdutoNovo ? codigo : null;
  final cadastrar = await mostrarCartaoAcao<bool>(
    context,
    construir: (ctx) => ConteudoCartaoAcao(
      ilustracao: const Caixa3D(tamanho: 72),
      titulo: 'Não achei',
      texto: texto,
      principal: novo == null ? 'Ler de novo' : 'Cadastrar com o código',
      aoPrincipal: () => Navigator.pop(ctx, novo != null),
      secundario: novo == null ? null : 'Ler de novo',
    ),
  );
  if (cadastrar == true && novo != null && context.mounted) {
    await abrirCadastroMaterial(
      context,
      ref,
      lido: ProdutoLido(descricao: '', gtin: novo.gtin, fonte: 'Código de barras lido'),
    );
  }
}
