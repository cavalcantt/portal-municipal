import 'package:equipe/equipe.dart';
import 'package:estoque/estoque.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nucleo/nucleo.dart';
import 'package:nucleo_ui/nucleo_ui.dart';

/// Usuário da sessão a partir do cadastro (cargo, regras do cargo e exceções da pessoa).
Usuario usuarioDoProfissional(WidgetRef ref, Profissional p) {
  final telas = [for (final g in ref.read(telasDoPortalProvider)) ...g.telas];
  return RegrasAcesso.usuarioDe(p, telas, ref.read(regrasCargoProvider));
}

/// Os dois acessos do app: um de administração e um de operação. O resto do
/// time continua cadastrado e entra pelo computador.
List<Profissional> acessosDoApp(List<Profissional> todos) {
  final ativos = todos.where((p) => p.ativo);
  final admin = ativos.where((p) => perfilDoCargo(p.cargo) == PerfilCelular.gestao);
  final operacao = ativos.where((p) => perfilDoCargo(p.cargo) == PerfilCelular.operacao);
  return [
    // Guilherme Cardassi, o diretor, responde pela administração
    ?admin.where((p) => p.codigo == '1').firstOrNull ?? admin.firstOrNull,
    ?operacao.where((p) => p.cargo == Cargo.operacional).firstOrNull ?? operacao.firstOrNull,
  ];
}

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
          if (org.temMarca) ...[
            MarcaEmpresa(nome: org.nome, logo: org.logo, asset: org.brasao, altura: 64, largura: 150),
            const SizedBox(height: Espaco.g),
          ],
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
          // o app tem dois acessos: quem acompanha e quem opera o galpão.
          // O cadastro de pessoas continua completo no computador.
          for (final p in acessosDoApp(ref.watch(profissionaisProvider)))
            Padding(
              padding: const EdgeInsets.only(bottom: Espaco.m),
              child: Superficie(
                padding: const EdgeInsets.all(Espaco.m + 2),
                raio: Raio.m,
                onTap: () => ref.read(usuarioProvider.notifier).entrar(usuarioDoProfissional(ref, p)),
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
                        Usuario(nome: p.nome, cargo: p.cargo, modulos: const {}).iniciais,
                        style: const TextStyle(fontSize: 13, color: Colors.white, fontWeight: FontWeight.w800),
                      ),
                    ),
                    const SizedBox(width: Espaco.m),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(p.nome, style: t.bodyMedium?.copyWith(fontWeight: FontWeight.w700)),
                          Text('${p.cargo.rotulo} · ${perfilDoCargo(p.cargo) == PerfilCelular.operacao ? 'operação' : 'administração'}', style: t.bodySmall),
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
