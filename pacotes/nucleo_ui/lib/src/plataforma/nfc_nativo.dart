import 'dart:async';
import 'dart:convert';
import 'dart:io' show Platform;
import 'dart:typed_data';

import 'package:nfc_manager/ndef_record.dart';
import 'package:nfc_manager/nfc_manager.dart';
import 'package:nfc_manager/nfc_manager_android.dart';

/// NFC do próprio aparelho (app Android). O link da placa vai num registro
/// NDEF do tipo URI, o mesmo que o Chrome grava: placa gravada pelo
/// navegador abre no app e vice-versa.
bool _disponivel = false;

/// Pergunta ao aparelho uma vez se tem NFC ligado (o app chama na abertura).
Future<void> prepararNfc() async {
  if (!Platform.isAndroid) return;
  try {
    _disponivel = await NfcManager.instance.checkAvailability() == NfcAvailability.enabled;
  } catch (_) {
    _disponivel = false;
  }
}

bool get nfcDisponivel => _disponivel;

// Prefixos de URI do padrão NDEF (o byte 0 do registro "U").
const _prefixos = ['', 'http://www.', 'https://www.', 'http://', 'https://'];

NdefRecord _registroUri(String url) {
  var codigo = 0;
  for (var i = _prefixos.length - 1; i > 0; i--) {
    if (url.startsWith(_prefixos[i])) {
      codigo = i;
      break;
    }
  }
  final resto = utf8.encode(url.substring(_prefixos[codigo].length));
  return NdefRecord(typeNameFormat: TypeNameFormat.wellKnown, type: Uint8List.fromList([0x55]), identifier: Uint8List(0), payload: Uint8List.fromList([codigo, ...resto]));
}

String? _textoDo(NdefRecord r) {
  if (r.typeNameFormat != TypeNameFormat.wellKnown || r.type.length != 1 || r.payload.isEmpty) return null;
  if (r.type[0] == 0x55) {
    final p = r.payload[0];
    return (p < _prefixos.length ? _prefixos[p] : '') + utf8.decode(r.payload.sublist(1), allowMalformed: true);
  }
  if (r.type[0] == 0x54) {
    final idioma = r.payload[0] & 0x3f;
    return utf8.decode(r.payload.sublist(1 + idioma), allowMalformed: true);
  }
  return null;
}

/// Abre a sessão, espera uma tag e roda [acao] nela. Fecha a sessão no fim.
Future<T> _comTag<T>(Duration espera, Future<T> Function(NdefAndroid ndef) acao, {required T semTag}) async {
  if (!_disponivel) throw UnsupportedError('Este aparelho não tem NFC ligado. Ligue o NFC nas configurações ou leia o QR.');
  final resultado = Completer<T>();
  await NfcManager.instance.startSession(
    pollingOptions: {NfcPollingOption.iso14443, NfcPollingOption.iso15693},
    onDiscovered: (tag) async {
      if (resultado.isCompleted) return;
      final ndef = NdefAndroid.from(tag);
      if (ndef == null) return resultado.completeError(UnsupportedError('Esta tag não é NDEF. Use uma tag NTAG213/215/216.'));
      try {
        resultado.complete(await acao(ndef));
      } catch (e) {
        if (!resultado.isCompleted) resultado.completeError(e);
      }
    },
  );
  try {
    return await resultado.future.timeout(espera, onTimeout: () => semTag);
  } finally {
    unawaited(NfcManager.instance.stopSession().catchError((_) {}));
  }
}

/// Grava o link (registro do tipo URL) na tag que a pessoa aproximar.
Future<void> gravarLinkNfc(String url) => _comTag<void>(const Duration(seconds: 30), (ndef) async {
  if (!ndef.isWritable) throw UnsupportedError('Esta tag está travada contra gravação.');
  await ndef.writeNdefMessage(NdefMessage(records: [_registroUri(url)]));
}, semTag: null);

/// Espera a pessoa aproximar uma tag e devolve o link gravado nela.
Future<String?> lerLinkNfc({Duration espera = const Duration(seconds: 20)}) => _comTag<String?>(espera, (ndef) async {
  final msg = ndef.cachedNdefMessage ?? await ndef.getNdefMessage();
  for (final r in msg?.records ?? const <NdefRecord>[]) {
    final t = _textoDo(r);
    if (t != null) return t;
  }
  return null;
}, semTag: null);
