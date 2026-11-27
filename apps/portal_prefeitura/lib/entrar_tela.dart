import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nucleo/nucleo.dart';
import 'package:nucleo_ui/nucleo_ui.dart';

/// Perfis da demonstração (enquanto o login com gov.br não entra).
const perfisDemonstracao = [
  Usuario(nome: 'Ana Paula Ribeiro', cargo: Cargo.secretario, modulos: {ModuloId.educacao}),
  Usuario(nome: 'Márcia Regina Lopes', cargo: Cargo.diretor, modulos: {ModuloId.educacao}, unidade: 'EMEF Prof.ª Clara Carvalho Ferreira'),
  Usuario(nome: 'Prof.ª Adriana Silva', cargo: Cargo.professor, modulos: {ModuloId.educacao}, unidade: 'EMEF Prof.ª Clara Carvalho Ferreira'),
  Usuario(nome: 'Prof.ª Luciana Ferreira', cargo: Cargo.professorAee, modulos: {ModuloId.educacao}, unidade: 'EMEF Prof.ª Clara Carvalho Ferreira'),
  Usuario(nome: 'Camila Mendes', cargo: Cargo.profissionalApoio, modulos: {ModuloId.educacao}, unidade: 'EMEF Prof.ª Clara Carvalho Ferreira'),
  Usuario(nome: 'Dra. Renata Oliveira', cargo: Cargo.nutricionista, modulos: {ModuloId.educacao}),
];

/// Entrada do portal com vitrine 3D editorial no desktop e seleção rápida de perfil.
class EntrarTela extends ConsumerWidget {
  const EntrarTela({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final m = ref.watch(municipioProvider);
    final t = Theme.of(context).textTheme;
    final cor = Theme.of(context).colorScheme.primary;
    final largura = MediaQuery.sizeOf(context).width;
    final largo = largura >= 900;

    final cartaoLogin = Cartao3DInterativo(
      intensidade: 0.45,
      child: Superficie(
        padding: const EdgeInsets.all(Espaco.xg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (!largo) ...[
              const Emblema3D(
                assetNome: 'boas_vindas.png',
                iconeFallback: Icons.account_balance_rounded,
                tamanho: 68,
              ),
              const SizedBox(height: Espaco.g),
            ],
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Pulso(cor: Cores.sucesso, tamanho: 7),
                const SizedBox(width: 6),
                Flexible(
                  child: Text('Ambiente oficial · Auriflama/SP', style: t.bodySmall?.copyWith(fontWeight: FontWeight.w700, color: cor)),
                ),
              ],
            ),
            const SizedBox(height: Espaco.p),
            Text(m.nomeCompleto, style: t.headlineSmall),
            const SizedBox(height: 2),
            Text('Portal de gestão municipal', style: t.bodyMedium?.copyWith(color: Cores.textoSuave)),
            const SizedBox(height: Espaco.gg),
            FilledButton.icon(
              style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(48)),
              onPressed: null,
              icon: const Icon(Icons.verified_user_outlined),
              label: const Text('Entrar com gov.br (em breve)'),
            ),
            const SizedBox(height: Espaco.gg),
            Text('ACESSO DEMONSTRAÇÃO', style: t.bodySmall?.copyWith(fontWeight: FontWeight.w700, letterSpacing: 1)),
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
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [Color.lerp(cor, Colors.white, 0.28)!, cor],
                          ),
                          borderRadius: BorderRadius.circular(Raio.m),
                          boxShadow: Sombras.flutuante(cor),
                        ),
                        alignment: Alignment.center,
                        child: Text(u.iniciais, style: const TextStyle(fontSize: 13, color: Colors.white, fontWeight: FontWeight.w800)),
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
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Expanded(flex: 11, child: _Vitrine3D(cor: cor)),
                        const SizedBox(width: Espaco.xg),
                        Expanded(flex: 9, child: cartaoLogin),
                      ],
                    )
                  : cartaoLogin,
            ),
          ),
        ),
      ),
    );
  }
}

class _Vitrine3D extends StatelessWidget {
  const _Vitrine3D({required this.cor});
  final Color cor;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Entrada(
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(Raio.xg),
          border: Border.all(color: Colors.white, width: 1.5),
          boxShadow: Sombras.media,
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color.lerp(Cores.superficie, cor, 0.11)!,
              Color.lerp(Cores.superficie, Cores.inclusao, 0.06)!,
              Cores.superficie,
            ],
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(Espaco.xg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(Espaco.m),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(Raio.g),
                      boxShadow: Sombras.leve,
                    ),
                    child: const Emblema3D(assetNome: 'boas_vindas.png', iconeFallback: Icons.account_balance_rounded, tamanho: 84),
                  ),
                  const SizedBox(width: Espaco.m),
                  Container(
                    padding: const EdgeInsets.all(Espaco.p),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(Raio.g),
                      boxShadow: Sombras.leve,
                    ),
                    child: const Emblema3D(assetNome: 'painel_rede.png', iconeFallback: Icons.map_rounded, tamanho: 62),
                  ),
                  const SizedBox(width: Espaco.m),
                  Container(
                    padding: const EdgeInsets.all(Espaco.p),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(Raio.g),
                      boxShadow: Sombras.leve,
                    ),
                    child: const Emblema3D(assetNome: 'inclusao.png', iconeFallback: Icons.diversity_3_rounded, tamanho: 54),
                  ),
                ],
              ),
              const SizedBox(height: Espaco.gg),
              Text('Gestão Escolar Integrada\n& Mapa Territorial Vivo', style: t.headlineSmall?.copyWith(fontSize: 28, height: 1.18)),
              const SizedBox(height: Espaco.m),
              Text(
                'Acompanhe unidades, frequência, inclusão AEE, frota escolar e indicadores federais em uma plataforma unificada.',
                style: t.bodyMedium?.copyWith(color: Cores.textoSuave),
              ),
              const SizedBox(height: Espaco.gg),
              Wrap(
                spacing: Espaco.p,
                runSpacing: Espaco.p,
                children: [
                  Etiqueta('Mapa Territorial HUD', icone: Icons.map_outlined, cor: cor),
                  const Etiqueta('Funil Creche & VAAR', icone: Icons.auto_graph_rounded, cor: Cores.sucesso),
                  const Etiqueta('Inclusão & Transporte', icone: Icons.directions_bus_outlined, cor: Cores.inclusao),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
