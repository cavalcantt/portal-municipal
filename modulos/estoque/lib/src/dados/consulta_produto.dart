import 'dart:convert';

import 'package:cadastros/cadastros.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;

import '../dominio/leitura.dart';

/// Endereço da função que lê a foto do rótulo (Supabase Edge Function
/// `ler-rotulo`). Entra no build: `--dart-define=LEITOR_ROTULO_URL=https://...`.
const _urlLeitor = String.fromEnvironment('LEITOR_ROTULO_URL');

/// Chave pública (anon) do Supabase, para chamar a função.
const _chavePublica = String.fromEnvironment('SUPABASE_ANON_KEY');

class FalhaLeitura implements Exception {
  const FalhaLeitura(this.mensagem);
  final String mensagem;

  @override
  String toString() => mensagem;
}

/// Busca o produto pelo código de barras e lê a foto do rótulo.
class ConsultaProduto {
  ConsultaProduto({http.Client? cliente}) : _http = cliente ?? http.Client();
  final http.Client _http;

  bool get leitorConfigurado => _urlLeitor.isNotEmpty;

  /// Procura o EAN na base aberta de produtos (Open Food Facts, gratuita, tem
  /// muito alimento brasileiro). Nulo se a base não conhece o código.
  Future<ProdutoLido?> porCodigoDeBarras(String gtin, Cadastros cad) async {
    final uri = Uri.https('world.openfoodfacts.org', '/api/v2/product/$gtin.json', {'fields': 'product_name_pt,product_name,brands,quantity,categories_tags,generic_name_pt'});
    final http.Response r;
    try {
      r = await _http.get(uri).timeout(const Duration(seconds: 8));
    } on Exception {
      throw const FalhaLeitura('Sem conexão com a base de produtos. Cadastre pela foto do rótulo ou digite.');
    }
    if (r.statusCode == 404) return null;
    if (r.statusCode != 200) throw FalhaLeitura('A base de produtos respondeu ${r.statusCode}.');
    final j = jsonDecode(utf8.decode(r.bodyBytes)) as Map<String, dynamic>;
    if (j['status'] != 1 || j['product'] is! Map) return null;
    final p = j['product'] as Map<String, dynamic>;
    final nome = [p['product_name_pt'], p['product_name'], p['generic_name_pt']].whereType<String>().firstWhere((s) => s.trim().isNotEmpty, orElse: () => '');
    if (nome.isEmpty) return null;
    final marca = (p['brands'] as String?)?.split(',').first.trim();
    final conteudo = (p['quantity'] as String?)?.trim();
    final tags = ((p['categories_tags'] as List?) ?? const []).whereType<String>().map((t) => t.split(':').last.replaceAll('-', ' ')).join(' ');
    return ProdutoLido(
      descricao: nome,
      marca: marca,
      conteudo: conteudo,
      gtin: gtin,
      fonte: 'Base de produtos (Open Food Facts)',
      categoria: Leitura.sugerirCategoria('$nome $tags', cad.categoriasAtivas),
      unidade: Leitura.sugerirUnidade(conteudo, cad.unidadesAtivas),
      controlaValidade: tags.isNotEmpty,
      confianca: 'alta',
    );
  }

  /// Manda a foto do rótulo para a leitura e devolve os campos. Sem o leitor
  /// configurado, devolve uma leitura de demonstração (e diz que é).
  Future<ProdutoLido> lerRotulo(Uint8List foto, String tipo, Cadastros cad) async {
    if (!leitorConfigurado) {
      await Future<void>.delayed(const Duration(milliseconds: 900));
      return ProdutoLido(
        descricao: 'Bolacha maisena',
        marca: null,
        conteudo: '200 g',
        unidade: 'pct',
        fonte: 'Demonstração (leitor de rótulo não configurado)',
        categoria: Leitura.sugerirCategoria('bolacha', cad.categoriasAtivas),
        controlaValidade: true,
        confianca: 'baixa',
        observacao: 'Modo demonstração: os campos são um exemplo. Com o leitor ligado, eles saem da foto.',
      );
    }
    final http.Response r;
    try {
      r = await _http
          .post(
            Uri.parse(_urlLeitor),
            headers: {'Content-Type': 'application/json', if (_chavePublica.isNotEmpty) 'Authorization': 'Bearer $_chavePublica'},
            body: jsonEncode({
              'imagem': base64Encode(foto),
              'tipo': tipo,
              'categorias': [
                for (final c in cad.categoriasAtivas) {'codigo': c.prefixo, 'nome': c.nome, 'descricao': c.descricao},
              ],
              'unidades': [for (final u in cad.unidadesAtivas) u.sigla],
            }),
          )
          .timeout(const Duration(seconds: 60));
    } on Exception {
      throw const FalhaLeitura('Sem conexão com o leitor. Tente de novo.');
    }
    final corpo = jsonDecode(utf8.decode(r.bodyBytes)) as Map<String, dynamic>;
    if (r.statusCode != 200) throw FalhaLeitura((corpo['erro'] as String?) ?? 'A leitura falhou (${r.statusCode}).');
    return ProdutoLido.doJson(corpo, fonte: 'Leitura do rótulo');
  }
}

final consultaProdutoProvider = Provider<ConsultaProduto>((ref) => ConsultaProduto());
