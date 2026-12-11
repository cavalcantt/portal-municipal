import 'package:cadastros/cadastros.dart';
import 'package:flutter/material.dart';
import 'package:nucleo_ui/nucleo_ui.dart';

/// Peças grandes do balcão: pensadas para quem tem pouca prática com
/// celular e tablet. Alvos grandes, pouco texto, ícone e número em destaque.

const _paleta = [Color(0xFF2563EB), Color(0xFF0F8A5F), Color(0xFF7C3AED), Color(0xFFD97706), Color(0xFFDB2777), Color(0xFF0891B2), Color(0xFF475569)];

Color corDaPessoa(String nome) => _paleta[nome.codeUnits.fold(0, (s, c) => s + c) % _paleta.length];

String iniciais(String nome) {
  final p = nome.replaceAll(RegExp(r'^(Dra?\.)\s*'), '').split(' ').where((x) => x.isNotEmpty).toList();
  if (p.isEmpty) return '?';
  return (p.first[0] + (p.length > 1 ? p.last[0] : '')).toUpperCase();
}

/// Bolinha com as iniciais na cor da pessoa (a mesma em todo lugar).
class AvatarPessoa extends StatelessWidget {
  const AvatarPessoa(this.nome, {super.key, this.tamanho = 64});
  final String nome;
  final double tamanho;

  @override
  Widget build(BuildContext context) {
    final cor = corDaPessoa(nome);
    return Container(
      width: tamanho,
      height: tamanho,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color.lerp(cor, Colors.white, .3)!, cor]),
        boxShadow: [BoxShadow(color: cor.withValues(alpha: .3), blurRadius: 12, offset: const Offset(0, 4))],
      ),
      child: Text(
        iniciais(nome),
        style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: tamanho * .36),
      ),
    );
  }
}

/// Cartão grande com o nome: um toque e a pessoa está identificada.
class CartaoPessoa extends StatelessWidget {
  const CartaoPessoa({super.key, required this.pessoa, required this.empresa, required this.aoTocar});
  final PessoaGrupo pessoa;
  final String empresa;
  final VoidCallback aoTocar;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Toque(
      onTap: aoTocar,
      child: Container(
        padding: const EdgeInsets.all(Espaco.g),
        decoration: BoxDecoration(color: Cores.superficie, borderRadius: BorderRadius.circular(Raio.xg), boxShadow: Sombras.leve),
        child: Column(
          children: [
            AvatarPessoa(pessoa.nome, tamanho: 72),
            const SizedBox(height: Espaco.m),
            Text(
              pessoa.nome,
              textAlign: TextAlign.center,
              style: t.titleLarge?.copyWith(fontWeight: FontWeight.w800),
            ),
            if (pessoa.funcao != null)
              Text(
                pessoa.funcao!,
                textAlign: TextAlign.center,
                style: t.bodyMedium?.copyWith(color: Cores.textoSuave),
              ),
            Text(
              empresa,
              textAlign: TextAlign.center,
              style: t.bodySmall?.copyWith(color: Cores.textoFraco),
            ),
          ],
        ),
      ),
    );
  }
}

/// Botão redondo grande de + e −.
class BotaoRedondo extends StatelessWidget {
  const BotaoRedondo({super.key, required this.icone, required this.aoTocar, this.cor, this.tamanho = 56});
  final IconData icone;
  final VoidCallback? aoTocar;
  final Color? cor;
  final double tamanho;

  @override
  Widget build(BuildContext context) {
    final c = cor ?? Theme.of(context).colorScheme.primary;
    return Material(
      color: aoTocar == null ? Cores.borda : c.withValues(alpha: .12),
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: aoTocar,
        child: SizedBox.square(
          dimension: tamanho,
          child: Icon(icone, size: tamanho * .55, color: aoTocar == null ? Cores.textoFraco : c),
        ),
      ),
    );
  }
}

/// Cartão grande de um material: ícone, nome e quanto tem. Tocar soma 1;
/// depois de escolhido aparecem o − e o + com o número bem grande.
class CartaoMaterial extends StatelessWidget {
  const CartaoMaterial({super.key, required this.item, required this.disponivel, required this.quantidade, required this.aoMudar, this.critico = false});
  final ItemCadastro item;

  /// Item crítico: o pedido espera o gestor aprovar (a pessoa vê antes de pedir).
  final bool critico;
  final double disponivel;
  final double quantidade;
  final ValueChanged<double> aoMudar;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final cor = Theme.of(context).colorScheme.primary;
    final escolhido = quantidade > 0;
    return Toque(
      onTap: quantidade < disponivel ? () => aoMudar(quantidade + 1) : null,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.all(Espaco.g),
        decoration: BoxDecoration(
          color: escolhido ? Color.lerp(Colors.white, cor, .08) : Cores.superficie,
          borderRadius: BorderRadius.circular(Raio.xg),
          boxShadow: escolhido ? Sombras.media : Sombras.leve,
        ),
        child: Column(
          children: [
            Row(
              children: [
                Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(color: cor.withValues(alpha: .12), borderRadius: BorderRadius.circular(Raio.g)),
                  child: Icon(item.categoria.icone, size: 32, color: cor),
                ),
                const Spacer(),
                if (critico && !escolhido)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(color: Cores.alerta.withValues(alpha: .14), borderRadius: BorderRadius.circular(Raio.total)),
                    child: const Text(
                      'Gestor aprova',
                      style: TextStyle(color: Cores.alerta, fontWeight: FontWeight.w700, fontSize: 12),
                    ),
                  ),
                if (escolhido)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                    decoration: BoxDecoration(color: cor, borderRadius: BorderRadius.circular(Raio.total)),
                    child: Text(
                      Formato.quantidade(quantidade),
                      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 20),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: Espaco.m),
            Align(
              alignment: Alignment.centerLeft,
              child: Text(item.descricao, style: t.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
            ),
            Align(
              alignment: Alignment.centerLeft,
              child: Text('Tem ${Formato.quantidade(disponivel)} ${item.unidade}', style: t.bodyMedium?.copyWith(color: Cores.textoSuave)),
            ),
            if (escolhido) ...[
              const SizedBox(height: Espaco.m),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  BotaoRedondo(icone: Icons.remove_rounded, aoTocar: () => aoMudar(quantidade - 1)),
                  Text(Formato.quantidade(quantidade), style: t.headlineMedium?.copyWith(fontWeight: FontWeight.w800)),
                  BotaoRedondo(icone: Icons.add_rounded, aoTocar: quantidade < disponivel ? () => aoMudar(quantidade + 1) : null),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Número grande do passo ("1 Quem é você?").
class TituloPasso extends StatelessWidget {
  const TituloPasso({super.key, required this.numero, required this.texto, this.direita});
  final int numero;
  final String texto;
  final Widget? direita;

  @override
  Widget build(BuildContext context) {
    final cor = Theme.of(context).colorScheme.primary;
    return Row(
      children: [
        Container(
          width: 44,
          height: 44,
          alignment: Alignment.center,
          decoration: BoxDecoration(color: cor, shape: BoxShape.circle),
          child: Text(
            '$numero',
            style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w800),
          ),
        ),
        const SizedBox(width: Espaco.m),
        Expanded(
          flex: 3,
          child: Text(texto, style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800)),
        ),
        if (direita != null) ...[
          const SizedBox(width: Espaco.m),
          Flexible(
            flex: 2,
            child: Align(alignment: Alignment.centerRight, child: direita),
          ),
        ],
      ],
    );
  }
}
