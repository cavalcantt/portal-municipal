import 'dart:async';
import 'dart:js_interop';
import 'dart:js_interop_unsafe';

import 'package:flutter/widgets.dart';

// Three.js r128 e os controles de órbita; depois o nosso galpão (asset do nucleo_ui).
const _three = 'https://cdnjs.cloudflare.com/ajax/libs/three.js/r128/three.min.js';
const _orbita = 'https://cdn.jsdelivr.net/npm/three@0.128.0/examples/js/controls/OrbitControls.js';
const _galpao = 'assets/packages/nucleo_ui/assets/galpao3d.js';

Future<bool>? _carregando;

/// Carrega os scripts uma vez e diz se o navegador tem WebGL.
Future<bool> prepararCena3d() => _carregando ??= _carregar();

Future<bool> _carregar() async {
  try {
    if (!globalContext.has('THREE')) await _script(_three);
    if (!(globalContext['THREE'] as JSObject).has('OrbitControls')) await _script(_orbita);
    if (!globalContext.has('Galpao3D')) await _script(_galpao);
    return _api.callMethod<JSBoolean>('suportado'.toJS).toDart;
  } catch (_) {
    _carregando = null;
    return false;
  }
}

JSObject get _api => globalContext['Galpao3D'] as JSObject;

Future<void> _script(String src) {
  final pronto = Completer<void>();
  final doc = globalContext['document'] as JSObject;
  final el = doc.callMethod<JSObject>('createElement'.toJS, 'script'.toJS);
  el['src'] = src.toJS;
  el['async'] = false.toJS;
  el['onload'] = ((JSAny? _) {
    if (!pronto.isCompleted) pronto.complete();
  }).toJS;
  el['onerror'] = ((JSAny? _) {
    if (!pronto.isCompleted) pronto.completeError(StateError('Não carregou $src'));
  }).toJS;
  (doc['head'] as JSObject).callMethod<JSAny?>('appendChild'.toJS, el);
  return pronto.future.timeout(const Duration(seconds: 20));
}

/// Uma cena aberta dentro de um elemento da página.
class Cena3d {
  Cena3d._(this._id);
  final JSNumber _id;

  static Cena3d criar(Object elemento, String dados, void Function(String tipo, String chave) aoEvento) {
    final id = _api.callMethod<JSNumber>('criar'.toJS, elemento as JSObject, dados.toJS, ((JSString tipo, JSString chave) => aoEvento(tipo.toDart, chave.toDart)).toJS);
    return Cena3d._(id);
  }

  void atualizar(String dados) => _api.callMethod<JSAny?>('atualizar'.toJS, _id, dados.toJS);
  void focar(String alvo) => _api.callMethod<JSAny?>('focar'.toJS, _id, alvo.toJS);
  void selecionar(String? chave) => _api.callMethod<JSAny?>('selecionar'.toJS, _id, (chave ?? '').toJS);
  void destruir() => _api.callMethod<JSAny?>('destruir'.toJS, _id);
}

/// O elemento da página onde a cena é desenhada.
Widget vistaCena3d(void Function(Object elemento) aoCriar) => HtmlElementView.fromTagName(tagName: 'div', onElementCreated: aoCriar);
