import 'dart:async';
import 'dart:js_interop';
import 'dart:js_interop_unsafe';

/// Chrome no Android expõe `NDEFReader`.
bool get nfcDisponivel => globalContext.has('NDEFReader');

/// No navegador não há nada a preparar.
Future<void> prepararNfc() async {}

JSObject _leitor() => (globalContext['NDEFReader'] as JSFunction).callAsConstructor<JSObject>();

/// Grava o link (registro do tipo URL) na tag que a pessoa aproximar.
Future<void> gravarLinkNfc(String url) async {
  if (!nfcDisponivel) throw UnsupportedError('Este navegador não grava NFC. Use o Chrome no Android.');
  final mensagem = {
    'records': [
      {'recordType': 'url', 'data': url},
    ],
  }.jsify();
  await _leitor().callMethod<JSPromise<JSAny?>>('write'.toJS, mensagem).toDart;
}

/// Espera a pessoa aproximar uma tag e devolve o link gravado nela.
Future<String?> lerLinkNfc({Duration espera = const Duration(seconds: 20)}) async {
  if (!nfcDisponivel) throw UnsupportedError('Este navegador não lê NFC. Leia o QR.');
  final leitor = _leitor();
  final resultado = Completer<String?>();
  leitor['onreading'] = ((JSObject evento) {
    final mensagem = evento['message'] as JSObject;
    final registros = (mensagem['records'] as JSArray<JSObject>).toDart;
    for (final r in registros) {
      final tipo = (r['recordType'] as JSString).toDart;
      if (tipo == 'url' || tipo == 'text') {
        final decodificador = (globalContext['TextDecoder'] as JSFunction).callAsConstructor<JSObject>();
        final texto = decodificador.callMethod<JSString>('decode'.toJS, r['data']);
        if (!resultado.isCompleted) resultado.complete(texto.toDart);
        return;
      }
    }
    if (!resultado.isCompleted) resultado.complete(null);
  }).toJS;
  await leitor.callMethod<JSPromise<JSAny?>>('scan'.toJS).toDart;
  return resultado.future.timeout(espera, onTimeout: () => null);
}
