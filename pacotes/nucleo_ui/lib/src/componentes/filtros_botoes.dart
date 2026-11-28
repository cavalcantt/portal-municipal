part of 'filtros.dart';

/// Botão de filtro (período, multifiltro): na cor do sistema, leve e com
/// ícone. Ativo = preenchido com a cor do sistema.
class BotaoFiltro extends StatelessWidget {
  const BotaoFiltro({super.key, required this.icone, required this.rotulo, required this.onTap, this.ativo = false});
  final IconData icone;
  final String rotulo;
  final VoidCallback onTap;
  final bool ativo;

  @override
  Widget build(BuildContext context) {
    final cor = Theme.of(context).colorScheme.primary;
    final frente = ativo ? Colors.white : cor;
    // a cor e a sombra ficam POR FORA do Material (por dentro escurecem o botão)
    return AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      decoration: BoxDecoration(color: ativo ? cor : cor.withValues(alpha: .08), borderRadius: BorderRadius.circular(Raio.m)),
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          borderRadius: BorderRadius.circular(Raio.m),
          onTap: onTap,
          // altura mínima do botão; se o rótulo quebrar a linha, o botão cresce
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: Medidas.botao),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: Espaco.g, vertical: Espaco.xs),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(icone, size: 18, color: frente),
                  const SizedBox(width: Espaco.p),
                  Flexible(
                    child: Text(
                      rotulo,
                      style: TextStyle(fontWeight: FontWeight.w600, color: frente),
                    ),
                  ),
                  const SizedBox(width: Espaco.xs),
                  Icon(Icons.expand_more_rounded, size: 18, color: frente),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Pílula do filtro rápido.
class _Pilula extends StatelessWidget {
  const _Pilula({required this.rotulo, required this.ativo, required this.cor, required this.onTap});
  final String rotulo;
  final bool ativo;
  final Color cor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => AnimatedContainer(
    duration: const Duration(milliseconds: 180),
    decoration: BoxDecoration(
      gradient: ativo ? LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color.lerp(cor, Colors.white, 0.16)!, cor]) : null,
      color: ativo ? null : Cores.superficie,
      borderRadius: BorderRadius.circular(Raio.total),
      border: Border.all(color: ativo ? cor : Cores.borda),
      boxShadow: ativo ? Sombras.flutuante(cor) : Sombras.leve,
    ),
    child: Material(
      type: MaterialType.transparency,
      child: InkWell(
        borderRadius: BorderRadius.circular(Raio.total),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
          child: Text(
            rotulo,
            style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600, color: ativo ? Colors.white : Cores.texto),
          ),
        ),
      ),
    ),
  );
}
