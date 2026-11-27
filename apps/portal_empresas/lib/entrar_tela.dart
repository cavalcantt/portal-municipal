import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nucleo/nucleo.dart';
import 'package:nucleo_ui/nucleo_ui.dart';

const _todos = {ModuloId.almoxarifado, ModuloId.identificacao, ModuloId.compras};

/// Perfis da demonstração (enquanto o login de verdade não entra).
const perfisDemonstracao = [
  Usuario(nome: 'Roberto Cardoso', cargo: Cargo.diretoria, modulos: _todos),
  Usuario(nome: 'Patrícia Gomes', cargo: Cargo.comprador, modulos: {ModuloId.compras, ModuloId.almoxarifado}),
  Usuario(nome: 'Juliana Prado', cargo: Cargo.almoxarife, modulos: {ModuloId.almoxarifado, ModuloId.identificacao}),
];

/// Entrada do portal das empresas: vitrine dos módulos e escolha do perfil.
class EntrarTela extends ConsumerWidget {
  const EntrarTela({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final org = ref.watch(organizacaoProvider);
    final t = Theme.of(context).textTheme;
    final cor = Theme.of(context).colorScheme.primary;
    final largo = MediaQuery.sizeOf(context).width >= 900;

    final cartao = Superficie(
      padding: const EdgeInsets.all(Espaco.xg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Pulso(cor: Cores.sucesso, tamanho: 7),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  'Ambiente de demonstração · ${org.cidadeUf}',
                  style: t.bodySmall?.copyWith(fontWeight: FontWeight.w700, color: cor),
                ),
              ),
            ],
          ),
          const SizedBox(height: Espaco.p),
          Text(org.nome, style: t.headlineSmall),
          Text('Gestão de estoque, compras, pessoas e financeiro', style: t.bodyMedium?.copyWith(color: Cores.textoSuave)),
          const SizedBox(height: Espaco.gg),
          Text('ENTRAR COMO', style: t.bodySmall?.copyWith(fontWeight: FontWeight.w700, letterSpacing: 1)),
          const SizedBox(height: Espaco.p),
          for (final u in perfisDemonstracao)
            Padding(
              padding: const EdgeInsets.only(bottom: Espaco.m),
              child: Superficie(
                padding: const EdgeInsets.all(Espaco.m + 2),
                raio: Raio.m,
                onTap: () => ref.read(usuarioProvider.notifier).entrar(u),
                child: Row(
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(colors: [Color.lerp(cor, Colors.white, .28)!, cor]),
                        borderRadius: BorderRadius.circular(Raio.m),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        u.iniciais,
                        style: const TextStyle(fontSize: 13, color: Colors.white, fontWeight: FontWeight.w800),
                      ),
                    ),
                    const SizedBox(width: Espaco.m),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(u.nome, style: t.bodyMedium?.copyWith(fontWeight: FontWeight.w700)),
                          Text(u.cargo.rotulo, style: t.bodySmall),
                        ],
                      ),
                    ),
                    const Icon(Icons.arrow_forward_rounded, size: 18),
                  ],
                ),
              ),
            ),
        ],
      ),
    );

    final vitrine = Entrada(
      child: Padding(
        padding: const EdgeInsets.all(Espaco.g),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Emblema3D(assetNome: 'modulo_almoxarifado.png', iconeFallback: Icons.inventory_2_rounded, tamanho: 96),
            const SizedBox(height: Espaco.gg),
            Text('Cada item com código,\ncada saída com motivo', style: t.headlineSmall?.copyWith(fontSize: 28, height: 1.18)),
            const SizedBox(height: Espaco.m),
            Text(
              'O estoque dá baixa no kit de cada serviço, avisa o que vence e o que está acabando, e o setor de compras recebe a sugestão do que pedir.',
              style: t.bodyMedium?.copyWith(color: Cores.textoSuave),
            ),
            const SizedBox(height: Espaco.gg),
            Wrap(
              spacing: Espaco.p,
              runSpacing: Espaco.p,
              children: [for (final m in ModuloId.disponiveisPara(org.tipo)) Etiqueta(m.nomePara(org.tipo), icone: m.icone, cor: org.contratou(m) ? cor : Cores.textoFraco)],
            ),
          ],
        ),
      ),
    );

    return Scaffold(
      body: FundoAmbiente(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(Espaco.gg),
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: largo ? 1040 : 440),
              child: largo
                  ? Row(
                      children: [
                        Expanded(flex: 11, child: vitrine),
                        const SizedBox(width: Espaco.xg),
                        Expanded(flex: 9, child: cartao),
                      ],
                    )
                  : cartao,
            ),
          ),
        ),
      ),
    );
  }
}
