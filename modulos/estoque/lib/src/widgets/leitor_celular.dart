import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:nucleo_ui/nucleo_ui.dart';

/// Leitor no celular, no jeito dos apps de leitura: a câmera grande com a
/// moldura, embaixo o botão redondo (abrir ou fechar a câmera), digitar o
/// código e a lanterna. Também lê a tag NFC e a foto do rótulo.
///
/// O QR da placa ou do produto e a tag NFC dão no mesmo lugar: o pop-up para
/// confirmar a entrada ou a saída.
class LeitorCelular extends StatefulWidget {
  const LeitorCelular({super.key, required this.aoLer, required this.aoFotografar, required this.resultado});

  /// Recebe o texto lido (QR, código de barras, link da tag ou digitado).
  final ValueChanged<String> aoLer;
  final ValueChanged<ImageSource> aoFotografar;

  /// O que foi lido (cartão do item, do produto novo ou o aviso).
  final Widget resultado;

  @override
  State<LeitorCelular> createState() => _LeitorCelularState();
}

class _LeitorCelularState extends State<LeitorCelular> {
  int _modo = 0;
  MobileScannerController? _camera;
  bool _aberta = false;
  bool _lanterna = false;
  bool _esperandoNfc = false;

  @override
  void dispose() {
    _camera?.dispose();
    super.dispose();
  }

  void _abrir() {
    _camera ??= MobileScannerController(detectionSpeed: DetectionSpeed.noDuplicates);
    setState(() => _aberta = true);
  }

  void _fechar() {
    _camera?.stop();
    setState(() {
      _aberta = false;
      _lanterna = false;
    });
  }

  void _lido(String v) {
    _fechar();
    widget.aoLer(v);
  }

  Future<void> _digitar() async {
    // sem controlador: o pop-up ainda se desenha enquanto fecha
    var texto = '';
    final v = await mostrarCartaoAcao<String>(
      context,
      construir: (ctx) => ConteudoCartaoAcao(
        ilustracao: const Caixa3D(tamanho: 72),
        titulo: 'Digitar o código',
        texto: 'Número do item, código de barras ou o código da placa (ex.: EST-0002).',
        miolo: TextField(
          autofocus: true,
          onChanged: (v) => texto = v,
          textCapitalization: TextCapitalization.characters,
          textInputAction: TextInputAction.search,
          decoration: const InputDecoration(labelText: 'Código', prefixIcon: Icon(Icons.keyboard_outlined)),
          onSubmitted: (v) => Navigator.pop(ctx, v),
        ),
        principal: 'Ler',
        aoPrincipal: () => Navigator.pop(ctx, texto),
        secundario: 'Cancelar',
      ),
    );
    if (v != null && v.trim().isNotEmpty) widget.aoLer(v.trim());
  }

  Future<void> _lerNfc() async {
    setState(() => _esperandoNfc = true);
    try {
      final lido = await lerLinkNfc();
      if (lido != null) widget.aoLer(lido);
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$e'.replaceFirst('Unsupported operation: ', ''))));
    } finally {
      if (mounted) setState(() => _esperandoNfc = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AlvoAjuda(
          id: 'modo',
          child: SeletorCapsulaFluida<int>(
            valorSelecionado: _modo,
            itens: const [
              ItemCapsula(valor: 0, rotulo: 'QR ou código', icone: Icons.qr_code_scanner_rounded),
              ItemCapsula(valor: 1, rotulo: 'Tag NFC', icone: Icons.nfc_rounded),
              ItemCapsula(valor: 2, rotulo: 'Rótulo', icone: Icons.photo_camera_outlined),
            ],
            aoMudar: (v) {
              _fechar();
              setState(() => _modo = v);
            },
          ),
        ),
        const SizedBox(height: Espaco.g),
        switch (_modo) {
          0 => _camerinha(context),
          1 => _nfc(context),
          _ => _rotulo(context),
        },
        const SizedBox(height: Espaco.m),
        Text(
          switch (_modo) {
            0 => 'Aponte para o QR da placa ou para o código de barras do produto.',
            1 => 'Encoste o celular na placa. O cartão para confirmar a quantidade abre sozinho.',
            _ => 'Fotografe o rótulo: o sistema lê nome, marca, lote e validade.',
          },
          textAlign: TextAlign.center,
          style: t.bodyLarge?.copyWith(color: Cores.textoSuave),
        ),
        const SizedBox(height: Espaco.g),
        _botoes(context),
        const SizedBox(height: Espaco.gg),
        AlvoAjuda(id: 'resultado', child: widget.resultado),
      ],
    );
  }

  /// Área da câmera com a moldura de leitura.
  Widget _camerinha(BuildContext context) {
    final cor = Theme.of(context).colorScheme.primary;
    return AspectRatio(
      aspectRatio: 1,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(Raio.xg),
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (_aberta && _camera != null)
              MobileScanner(
                controller: _camera,
                onDetect: (cap) {
                  final v = cap.barcodes.map((b) => b.rawValue).whereType<String>().firstOrNull;
                  if (v != null) _lido(v);
                },
                errorBuilder: (context, e) => ColoredBox(
                  color: Cores.superficie,
                  child: Center(
                    child: Padding(padding: const EdgeInsets.all(Espaco.g), child: Text('Não deu para abrir a câmera (${e.errorCode.name}). Toque em "Digitar".', textAlign: TextAlign.center)),
                  ),
                ),
              )
            else
              DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [cor.withValues(alpha: .06), cor.withValues(alpha: .14)]),
                ),
                child: const Center(child: Caixa3D(tamanho: 150)),
              ),
            // moldura: quatro cantos arredondados no meio
            const Padding(padding: EdgeInsets.all(Espaco.xg + Espaco.p), child: CustomPaint(painter: _Moldura())),
          ],
        ),
      ),
    );
  }

  Widget _nfc(BuildContext context) {
    final cor = Theme.of(context).colorScheme.primary;
    final t = Theme.of(context).textTheme;
    return AspectRatio(
      aspectRatio: 1,
      child: Container(
        decoration: BoxDecoration(color: cor.withValues(alpha: .06), borderRadius: BorderRadius.circular(Raio.xg)),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Stack(
              alignment: Alignment.center,
              children: [
                if (_esperandoNfc) Pulso(cor: cor, tamanho: 120),
                Container(
                  width: 112,
                  height: 112,
                  decoration: const BoxDecoration(color: Cores.superficie, shape: BoxShape.circle, boxShadow: Sombras.leve),
                  child: Icon(Icons.nfc_rounded, size: 56, color: cor),
                ),
              ],
            ),
            const SizedBox(height: Espaco.g),
            Text(_esperandoNfc ? 'Aproxime da placa' : 'Tag NFC', style: t.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
            if (!nfcDisponivel)
              Padding(
                padding: const EdgeInsets.fromLTRB(Espaco.gg, Espaco.p, Espaco.gg, 0),
                child: Text('Neste aparelho, encoste com a tela desbloqueada: a placa abre o link sozinha.', textAlign: TextAlign.center, style: t.bodySmall),
              ),
          ],
        ),
      ),
    );
  }

  Widget _rotulo(BuildContext context) {
    final cor = Theme.of(context).colorScheme.primary;
    return AspectRatio(
      aspectRatio: 1,
      child: DecoratedBox(
        decoration: BoxDecoration(color: cor.withValues(alpha: .06), borderRadius: BorderRadius.circular(Raio.xg)),
        child: const Stack(
          fit: StackFit.expand,
          children: [
            Center(child: Caixa3D(forma: FormaCaixa3D.pilha, tamanho: 150)),
            Padding(padding: EdgeInsets.all(Espaco.xg + Espaco.p), child: CustomPaint(painter: _Moldura())),
          ],
        ),
      ),
    );
  }

  /// Linha de baixo: um botão de cada lado e o grande redondo no meio.
  Widget _botoes(BuildContext context) {
    final cor = Theme.of(context).colorScheme.primary;
    Widget lateral(IconData icone, String dica, VoidCallback? acao, {bool ativo = false}) => IconButton(
      tooltip: dica,
      onPressed: acao,
      style: IconButton.styleFrom(minimumSize: const Size(52, 52), backgroundColor: ativo ? cor.withValues(alpha: .14) : Cores.superficie, foregroundColor: ativo ? cor : Cores.textoSuave),
      icon: Icon(icone),
    );
    final (iconeMeio, dicaMeio, acaoMeio) = switch (_modo) {
      0 => (_aberta ? Icons.close_rounded : Icons.qr_code_scanner_rounded, _aberta ? 'Fechar a câmera' : 'Abrir a câmera', _aberta ? _fechar : _abrir),
      1 => (Icons.nfc_rounded, 'Ler a tag NFC', _esperandoNfc || !nfcDisponivel ? null : _lerNfc),
      _ => (Icons.photo_camera_rounded, 'Tirar foto do rótulo', () => widget.aoFotografar(ImageSource.camera)),
    };
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        if (_modo == 2) lateral(Icons.image_outlined, 'Escolher uma foto', () => widget.aoFotografar(ImageSource.gallery)) else lateral(Icons.keyboard_outlined, 'Digitar o código', _digitar),
        Tooltip(
          message: dicaMeio,
          child: Semantics(
            button: true,
            label: dicaMeio,
            child: Material(
              color: Cores.superficie,
              shape: const CircleBorder(),
              elevation: 2,
              shadowColor: Colors.black26,
              child: InkWell(
                customBorder: const CircleBorder(),
                onTap: acaoMeio,
                child: Container(
                  width: 78,
                  height: 78,
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: Cores.texto, width: 3)),
                  child: DecoratedBox(
                    decoration: BoxDecoration(color: acaoMeio == null ? Cores.textoFraco : Cores.texto, shape: BoxShape.circle),
                    child: Icon(iconeMeio, color: Colors.white, size: 28),
                  ),
                ),
              ),
            ),
          ),
        ),
        if (_modo == 0)
          lateral(
            _lanterna ? Icons.flash_on_rounded : Icons.flash_off_rounded,
            _lanterna ? 'Apagar a lanterna' : 'Acender a lanterna',
            _aberta
                ? () {
                    _camera?.toggleTorch();
                    setState(() => _lanterna = !_lanterna);
                  }
                : null,
            ativo: _lanterna,
          )
        else
          lateral(Icons.keyboard_outlined, 'Digitar o código', _digitar),
      ],
    );
  }
}

/// Quatro cantos arredondados da área de leitura.
class _Moldura extends CustomPainter {
  const _Moldura();

  @override
  void paint(Canvas canvas, Size s) {
    final p = Paint()
      ..color = Colors.white
      ..strokeWidth = 4
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    final sombra = Paint()
      ..color = Colors.black.withValues(alpha: .18)
      ..strokeWidth = 6
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    final l = s.shortestSide * .18;
    const r = 18.0;
    Path canto(Offset o, double dx, double dy) => Path()
      ..moveTo(o.dx, o.dy + dy * l)
      ..lineTo(o.dx, o.dy + dy * r)
      ..quadraticBezierTo(o.dx, o.dy, o.dx + dx * r, o.dy)
      ..lineTo(o.dx + dx * l, o.dy);
    for (final c in [canto(Offset.zero, 1, 1), canto(Offset(s.width, 0), -1, 1), canto(Offset(0, s.height), 1, -1), canto(Offset(s.width, s.height), -1, -1)]) {
      canvas.drawPath(c, sombra);
      canvas.drawPath(c, p);
    }
  }

  @override
  bool shouldRepaint(_Moldura old) => false;
}
