import 'dart:convert';
import 'dart:io' show Platform;

import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter/widgets.dart';
import 'package:webview_flutter/webview_flutter.dart';

/// Cena 3D no app (Android/iOS): o mesmo galpao3d.js da web, dentro de uma
/// WebView. A ponte leva os comandos do Flutter para o galpão e os cliques
/// do galpão de volta, então a tela que usa não muda nada.
Future<bool> prepararCena3d() async => Platform.isAndroid || Platform.isIOS;

const _three = 'https://cdnjs.cloudflare.com/ajax/libs/three.js/r128/three.min.js';
const _orbita = 'https://cdn.jsdelivr.net/npm/three@0.128.0/examples/js/controls/OrbitControls.js';
String? _galpao;

/// O que a vista entrega para o [Cena3d.criar]: a WebView e a fila de comandos
/// que esperam a página terminar de carregar.
class _Ponte {
  _Ponte(this.controle);
  final WebViewController controle;
  final _fila = <String>[];
  bool _pronta = false;
  void Function(String tipo, String chave)? aoEvento;

  void rodar(String js) => _pronta ? controle.runJavaScript(js) : _fila.add(js);

  void ficouPronta() {
    _pronta = true;
    for (final js in _fila) {
      controle.runJavaScript(js);
    }
    _fila.clear();
  }
}

/// Uma cena aberta dentro da WebView.
class Cena3d {
  Cena3d._(this._ponte);
  final _Ponte _ponte;

  static Cena3d criar(Object elemento, String dados, void Function(String tipo, String chave) aoEvento) {
    final p = elemento as _Ponte..aoEvento = aoEvento;
    p.rodar('window.__cena = Galpao3D.criar(document.getElementById("cena"), ${jsonEncode(dados)}, (t, k) => Ponte.postMessage(t + "\u0001" + k));');
    return Cena3d._(p);
  }

  void atualizar(String dados) => _ponte.rodar('Galpao3D.atualizar(window.__cena, ${jsonEncode(dados)});');
  void focar(String alvo) => _ponte.rodar('Galpao3D.focar(window.__cena, ${jsonEncode(alvo)});');
  void selecionar(String? chave) => _ponte.rodar('Galpao3D.selecionar(window.__cena, ${jsonEncode(chave ?? '')});');
  void destruir() => _ponte.rodar('Galpao3D.destruir(window.__cena);');
}

/// A WebView onde a cena é desenhada.
Widget vistaCena3d(void Function(Object elemento) aoCriar) => _VistaCena3d(aoCriar: aoCriar);

class _VistaCena3d extends StatefulWidget {
  const _VistaCena3d({required this.aoCriar});
  final void Function(Object elemento) aoCriar;

  @override
  State<_VistaCena3d> createState() => _VistaCena3dState();
}

class _VistaCena3dState extends State<_VistaCena3d> {
  late final _Ponte _ponte;

  @override
  void initState() {
    super.initState();
    final c = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(const Color(0x00000000))
      ..addJavaScriptChannel(
        'Ponte',
        onMessageReceived: (m) {
          final partes = m.message.split('\u0001');
          _ponte.aoEvento?.call(partes.first, partes.length > 1 ? partes[1] : '');
        },
      )
      ..setNavigationDelegate(NavigationDelegate(onPageFinished: (_) => _ponte.ficouPronta()));
    _ponte = _Ponte(c);
    widget.aoCriar(_ponte);
    _carregar(c);
  }

  Future<void> _carregar(WebViewController c) async {
    _galpao ??= await rootBundle.loadString('packages/nucleo_ui/assets/galpao3d.js');
    // o galpão vem embutido; o three.js vem do mesmo endereço que a web usa
    final html =
        '<!doctype html><html><head><meta name="viewport" content="width=device-width,initial-scale=1,maximum-scale=1,user-scalable=no">'
        '<style>html,body{margin:0;height:100%;overflow:hidden;background:transparent}#cena{position:absolute;inset:0}</style>'
        '<script src="$_three"></script><script src="$_orbita"></script><script>${_galpao!.replaceAll('</script>', r'<\/script>')}</script>'
        '</head><body><div id="cena"></div></body></html>';
    await c.loadHtmlString(html, baseUrl: 'https://localhost/');
  }

  @override
  Widget build(BuildContext context) => WebViewWidget(controller: _ponte.controle);
}
